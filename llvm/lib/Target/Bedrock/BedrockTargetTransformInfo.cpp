//===-- BedrockTargetTransformInfo.cpp - Bedrock costs --------------------===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//

#include "BedrockTargetTransformInfo.h"
#include "llvm/Analysis/LoopInfo.h"
#include "llvm/Analysis/ScalarEvolution.h"
#include "llvm/Analysis/ScalarEvolutionExpressions.h"
#include "llvm/IR/PatternMatch.h"
#include "llvm/Transforms/Utils/ScalarEvolutionExpander.h"

using namespace llvm;
using namespace llvm::PatternMatch;

/// A loop can count down with DJcc in place of its own counter when the counter
/// has no other use than to end the loop.
bool BedrockTTIImpl::isHardwareLoopProfitable(Loop *L, ScalarEvolution &SE,
                                              AssumptionCache &AC,
                                              TargetLibraryInfo *LibInfo,
                                              HardwareLoopInfo &Info) const {
  BasicBlock *Latch = L->getLoopLatch();
  BasicBlock *Preheader = L->getLoopPreheader();
  if (!Latch || !Preheader || !L->isLoopExiting(Latch))
    return false;
  auto *Jump = dyn_cast<BranchInst>(Latch->getTerminator());
  if (!Jump)
    return false;
  auto *Compare = dyn_cast<ICmpInst>(Jump->getCondition());
  if (!Compare || !Compare->hasOneUse())
    return false;

  for (PHINode &Phi : L->getHeader()->phis()) {
    Value *Next = Phi.getIncomingValueForBlock(Latch);
    const APInt *Step;
    if (!match(Next, m_Add(m_Specific(&Phi), m_APInt(Step))))
      continue;
    bool IsNew = is_contained(Compare->operands(), Next);
    if (IsNew == is_contained(Compare->operands(), &Phi))
      continue;
    if (!Next->hasNUses(IsNew ? 2 : 1) || !Phi.hasNUses(IsNew ? 1 : 2))
      continue;
    // It counts down to the end already.
    const APInt *End;
    if (Step->isAllOnes() && match(Compare->getOperand(1), m_APInt(End)) &&
        (End->isZero() || (IsNew ? End->isAllOnes() : End->isOne())))
      return false;

    const SCEV *Count = SE.getExitCount(L, Latch);
    if (isa<SCEVCouldNotCompute>(Count) ||
        SE.getTypeSizeInBits(Count->getType()) > 64)
      return false;
    if (!isa<SCEVConstant>(Count)) {
      SCEVExpander Expander(SE, "count");
      TargetTransformInfo TTI(std::make_unique<BedrockTTIImpl>(*this));
      if (Expander.isHighCostExpansion(Count, L, 2, &TTI,
                                       Preheader->getTerminator()))
        return false;
    }
    LLVMContext &C = Phi.getContext();
    Info.CountType = SE.getTypeSizeInBits(Count->getType()) > 32
                         ? Type::getInt64Ty(C)
                         : Type::getInt32Ty(C);
    Info.LoopDecrement = ConstantInt::get(Info.CountType, 1);
    Info.CounterInReg = true;
    Info.IsNestingLegal = true;
    return true;
  }
  return false;
}

//===----------------------------------------------------------------------===//
// Vectors.
//===----------------------------------------------------------------------===//

bool BedrockTTIImpl::isElementTypeLegalForScalableVector(Type *Ty) const {
  if (!ST->hasVECTOR())
    return false;
  if (Ty->isPointerTy())
    return true;
  if (Ty->isFloatTy() || Ty->isDoubleTy())
    return ST->hasVECTORFP();
  return Ty->isIntegerTy(1) || Ty->isIntegerTy(8) || Ty->isIntegerTy(16) ||
         Ty->isIntegerTy(32) || Ty->isIntegerTy(64);
}

std::optional<InstructionCost>
BedrockTTIImpl::getVectorRegisters(Type *Ty) const {
  auto *VT = dyn_cast<ScalableVectorType>(Ty);
  if (!VT || !isElementTypeLegalForScalableVector(VT->getElementType()))
    return std::nullopt;
  // An integer can be in a wider element. A floating-point value cannot.
  unsigned Bits = VT->getElementType()->isFloatTy() ? 32 : 64;
  if (VT->getMinNumElements() * Bits < 128)
    return std::nullopt;
  return getTypeLegalizationCost(Ty).first;
}

/// The expansion only has fixed vectors.
bool BedrockTTIImpl::shouldExpandReduction(const IntrinsicInst *II) const {
  return none_of(II->args(), [](const Use &U) {
    return isa<ScalableVectorType>(U->getType());
  });
}

bool BedrockTTIImpl::isLegalToVectorizeReduction(
    const RecurrenceDescriptor &Reduction, ElementCount VF) const {
  if (!VF.isScalable())
    return true;
  switch (Reduction.getRecurrenceKind()) {
  case RecurKind::Add:
  case RecurKind::Sub:
  case RecurKind::And:
  case RecurKind::Or:
  case RecurKind::Xor:
  case RecurKind::SMin:
  case RecurKind::SMax:
  case RecurKind::UMin:
  case RecurKind::UMax:
  case RecurKind::FAdd:
  case RecurKind::FMulAdd:
  case RecurKind::FMin:
  case RecurKind::FMax:
  case RecurKind::AnyOf:
    return true;
  default:
    return false;
  }
}

InstructionCost BedrockTTIImpl::getArithmeticInstrCost(
    unsigned Opcode, Type *Ty, TTI::TargetCostKind CostKind,
    TTI::OperandValueInfo Op1Info, TTI::OperandValueInfo Op2Info,
    ArrayRef<const Value *> Args, const Instruction *CxtI) const {
  if (isa<ScalableVectorType>(Ty)) {
    auto Registers = getVectorRegisters(Ty);
    if (!Registers)
      return InstructionCost::getInvalid();
    // A division by a constant is a multiplication with shifts and additions.
    if (Op2Info.isConstant() && Op2Info.isUniform())
      switch (Opcode) {
      case Instruction::UDiv:
      case Instruction::SDiv:
        return *Registers * 4;
      case Instruction::URem:
      case Instruction::SRem:
        return *Registers * 6;
      }
  }
  return BaseT::getArithmeticInstrCost(Opcode, Ty, CostKind, Op1Info, Op2Info,
                                       Args, CxtI);
}

InstructionCost BedrockTTIImpl::getMemoryOpCost(
    unsigned Opcode, Type *Src, Align Alignment, unsigned AddressSpace,
    TTI::TargetCostKind CostKind, TTI::OperandValueInfo OpInfo,
    const Instruction *I) const {
  if (!isa<ScalableVectorType>(Src))
    return BaseT::getMemoryOpCost(Opcode, Src, Alignment, AddressSpace,
                                  CostKind, OpInfo, I);
  auto Registers = getVectorRegisters(Src);
  return Registers ? *Registers : InstructionCost::getInvalid();
}

InstructionCost BedrockTTIImpl::getIntrinsicInstrCost(
    const IntrinsicCostAttributes &ICA, TTI::TargetCostKind CostKind) const {
  Type *Ty = ICA.getReturnType();
  if (!isa<ScalableVectorType>(Ty) &&
      none_of(ICA.getArgTypes(), IsaPred<ScalableVectorType>))
    return BaseT::getIntrinsicInstrCost(ICA, CostKind);
  auto Registers = getVectorRegisters(Ty);
  // PFIRST, and the number of elements where there is none.
  if (ICA.getID() == Intrinsic::experimental_cttz_elts)
    if (auto Masks = getVectorRegisters(ICA.getArgTypes()[0]))
      return *Masks * 3;
  if (Registers)
    switch (ICA.getID()) {
    // PLOOP makes the mask when it jumps to the next iteration.
    case Intrinsic::get_active_lane_mask:
      return *Registers == 1 ? 0 : *Registers * 4;
    case Intrinsic::usub_sat:
      return *Registers * 2;
    case Intrinsic::uadd_sat:
      return *Registers * 3;
    }
  // The loop vectorizer compares the values of invalid costs, and a call to no
  // function has the value 0.
  InstructionCost Cost = BaseT::getIntrinsicInstrCost(ICA, CostKind);
  return Cost.isValid() ? Cost : InstructionCost::getInvalid();
}

/// VECADD adds a multiple of vscale, which it can only do in the same block.
bool BedrockTTIImpl::isProfitableToSinkOperands(
    Instruction *I, SmallVectorImpl<Use *> &Ops) const {
  if (!ST->hasVECTOR() || !I->getType()->isIntOrPtrTy() ||
      (I->getOpcode() != Instruction::Add && !isa<GetElementPtrInst>(I)))
    return false;
  for (Use &U : I->operands()) {
    if (match(U.get(), m_VScale())) {
      Ops.push_back(&U);
      return true;
    }
    if (match(U.get(), m_Shl(m_VScale(), m_ConstantInt())) ||
        match(U.get(), m_Mul(m_VScale(), m_ConstantInt()))) {
      Ops.push_back(&cast<Instruction>(U)->getOperandUse(0));
      Ops.push_back(&U);
      return true;
    }
  }
  return false;
}

InstructionCost BedrockTTIImpl::getMemIntrinsicInstrCost(
    const MemIntrinsicCostAttributes &MICA,
    TTI::TargetCostKind CostKind) const {
  if (!isa<ScalableVectorType>(MICA.getDataType()))
    return BaseT::getMemIntrinsicInstrCost(MICA, CostKind);
  switch (MICA.getID()) {
  case Intrinsic::masked_load:
  case Intrinsic::masked_store:
    if (auto Registers = getVectorRegisters(MICA.getDataType())) {
      // An access to narrow elements packs its predicate, one size at a time.
      auto *VT = cast<ScalableVectorType>(MICA.getDataType());
      unsigned Element = 128 / std::min(VT->getMinNumElements(), 16u);
      unsigned Memory = DL.getTypeSizeInBits(VT->getElementType());
      return *Registers + (Element > Memory ? Log2_32(Element / Memory) : 0);
    }
    return InstructionCost::getInvalid();
  default:
    return InstructionCost::getInvalid();
  }
}

/// Each step to elements of two times or half the size is one instruction for
/// each register of the wider type.
InstructionCost BedrockTTIImpl::getCastInstrCost(unsigned Opcode, Type *Dst,
                                                 Type *Src,
                                                 TTI::CastContextHint CCH,
                                                 TTI::TargetCostKind CostKind,
                                                 const Instruction *I) const {
  if (!isa<ScalableVectorType>(Dst) || !isa<ScalableVectorType>(Src))
    return BaseT::getCastInstrCost(Opcode, Dst, Src, CCH, CostKind, I);
  auto From = getVectorRegisters(Src), To = getVectorRegisters(Dst);
  if (!From || !To)
    return InstructionCost::getInvalid();
  InstructionCost Registers = std::max(*From, *To);
  unsigned FromBits = DL.getTypeSizeInBits(Src->getScalarType());
  unsigned ToBits = DL.getTypeSizeInBits(Dst->getScalarType());
  unsigned Steps = 0;
  if (FromBits != 1 && ToBits != 1)
    Steps = AbsoluteDifference(Log2_32(FromBits), Log2_32(ToBits));
  switch (Opcode) {
  case Instruction::BitCast:
  case Instruction::PtrToInt:
  case Instruction::IntToPtr:
    return 0;
  case Instruction::ZExt:
  case Instruction::Trunc:
    return Registers * std::max(Steps, 1u);
  case Instruction::SExt:
    return Registers * (Steps + 1);
  case Instruction::FPToSI:
  case Instruction::FPToUI:
  case Instruction::SIToFP:
  case Instruction::UIToFP: {
    // An integer of another size changes to that of the floating-point type.
    bool ToFloat = Dst->getScalarType()->isFloatingPointTy();
    if ((ToFloat ? FromBits : ToBits) > (ToFloat ? ToBits : FromBits))
      return InstructionCost::getInvalid();
    return Registers * (Steps + 1);
  }
  default:
    return InstructionCost::getInvalid();
  }
}

InstructionCost BedrockTTIImpl::getShuffleCost(
    TTI::ShuffleKind Kind, VectorType *DstTy, VectorType *SrcTy,
    ArrayRef<int> Mask, TTI::TargetCostKind CostKind, int Index,
    VectorType *SubTp, ArrayRef<const Value *> Args,
    const Instruction *CxtI) const {
  if (!isa<ScalableVectorType>(SrcTy))
    return BaseT::getShuffleCost(Kind, DstTy, SrcTy, Mask, CostKind, Index,
                                 SubTp, Args, CxtI);
  auto Registers = getVectorRegisters(SrcTy);
  if (!Registers)
    return InstructionCost::getInvalid();
  switch (Kind) {
  case TTI::SK_Broadcast:
    return 1;
  case TTI::SK_Reverse:
    return *Registers;
  default:
    return InstructionCost::getInvalid();
  }
}

InstructionCost BedrockTTIImpl::getArithmeticReductionCost(
    unsigned Opcode, VectorType *Ty, std::optional<FastMathFlags> FMF,
    TTI::TargetCostKind CostKind) const {
  if (!isa<ScalableVectorType>(Ty))
    return BaseT::getArithmeticReductionCost(Opcode, Ty, FMF, CostKind);
  auto Registers = getVectorRegisters(Ty);
  // A strict sum starts from a value, and VFREDADD starts from -0.
  if (!Registers || TTI::requiresOrderedReduction(FMF))
    return InstructionCost::getInvalid();
  switch (Opcode) {
  case Instruction::Add:
  case Instruction::And:
  case Instruction::Or:
  case Instruction::Xor:
  case Instruction::FAdd:
    return *Registers + 1;
  default:
    return InstructionCost::getInvalid();
  }
}

InstructionCost
BedrockTTIImpl::getMinMaxReductionCost(Intrinsic::ID IID, VectorType *Ty,
                                       FastMathFlags FMF,
                                       TTI::TargetCostKind CostKind) const {
  if (!isa<ScalableVectorType>(Ty))
    return BaseT::getMinMaxReductionCost(IID, Ty, FMF, CostKind);
  auto Registers = getVectorRegisters(Ty);
  if (!Registers || IID == Intrinsic::minimum || IID == Intrinsic::maximum)
    return InstructionCost::getInvalid();
  return *Registers + 1;
}
