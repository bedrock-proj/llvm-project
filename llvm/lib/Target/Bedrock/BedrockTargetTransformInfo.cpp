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
#include "llvm/Analysis/ValueTracking.h"
#include "llvm/IR/GetElementPtrTypeIterator.h"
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
  // A narrow value can be in a 64-bit element.
  if (VT->getMinNumElements() < 2)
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

namespace {
/// How a scalar value changes from one iteration of a loop to the next.
struct Variation {
  enum { Fixed, Series, Any } Form = Fixed;
  int64_t Step = 0;  // Of a series, or 0 where it is not a constant.
  unsigned Bits = 0; // The signed bits that hold any value.
};
} // end anonymous namespace

/// The loop of an access is not known here. A value from another block that is
/// no phi is taken for one from outside of it.
static Variation getVariation(const Value *V, const Instruction &Access,
                              unsigned Depth = 0) {
  unsigned Width = V->getType()->isPointerTy()
                       ? 64
                       : V->getType()->getScalarSizeInBits();
  auto *I = dyn_cast<Instruction>(V);
  Variation Other{Variation::Any, 0, Width};
  if (!I)
    return {Variation::Fixed, 0, Width};
  if (Depth == 8)
    return Other;
  const Value *X, *Y;
  const APInt *C;
  if (auto *Phi = dyn_cast<PHINode>(I)) {
    // A pointer that moves by a constant.
    if (Phi->getType()->isPointerTy()) {
      const DataLayout &DL = Phi->getDataLayout();
      for (const Value *Next : Phi->incoming_values()) {
        APInt Offset(DL.getIndexTypeSizeInBits(Next->getType()), 0);
        if (Next != Phi && Next->stripAndAccumulateConstantOffsets(
                               DL, Offset, /*AllowNonInbounds=*/true) == Phi)
          return {Variation::Series, Offset.getSExtValue(), Width};
      }
      return Other;
    }
    BinaryOperator *Next;
    Value *Start, *Step;
    if (!matchSimpleRecurrence(Phi, Next, Start, Step) ||
        Next->getOpcode() != Instruction::Add)
      return Other;
    return {Variation::Series,
            match(Step, m_APInt(C)) && C->isSignedIntN(32) ? C->getSExtValue()
                                                           : 0,
            Width};
  }
  if (match(I, m_ZExtOrSExt(m_Value(X)))) {
    Variation From = getVariation(X, Access, Depth + 1);
    if (isa<ZExtInst>(I))
      ++From.Bits;
    return From;
  }
  if (match(I, m_Not(m_Value(X)))) {
    Variation From = getVariation(X, Access, Depth + 1);
    From.Step = -From.Step;
    return From;
  }
  if (match(I, m_AddLike(m_Value(X), m_Value(Y))) ||
      match(I, m_Sub(m_Value(X), m_Value(Y)))) {
    Variation A = getVariation(X, Access, Depth + 1);
    Variation B = getVariation(Y, Access, Depth + 1);
    if (I->getOpcode() == Instruction::Sub)
      B.Step = -B.Step;
    if (A.Form == Variation::Fixed)
      std::swap(A, B);
    if (B.Form != Variation::Fixed)
      return Other;
    // Only in 64 bits, a fixed number goes to the base.
    if (Width != 64)
      A.Bits = std::min(std::max(A.Bits, B.Bits) + 1, Width);
    return A;
  }
  if (match(I, m_Shl(m_Value(X), m_APInt(C))) && C->ult(32)) {
    Variation From = getVariation(X, Access, Depth + 1);
    From.Step <<= C->getZExtValue();
    return From;
  }
  if (match(I, m_Mul(m_Value(X), m_Value(Y)))) {
    Variation A = getVariation(X, Access, Depth + 1);
    Variation B = getVariation(Y, Access, Depth + 1);
    if (A.Form == Variation::Fixed && B.Form != Variation::Fixed) {
      std::swap(A, B);
      std::swap(X, Y);
    }
    if (B.Form != Variation::Fixed)
      return Other;
    A.Step = match(Y, m_APInt(C)) && C->isSignedIntN(16)
                 ? A.Step * C->getSExtValue()
                 : 0;
    return A;
  }
  return I->getParent() == Access.getParent() ? Other
                                              : Variation{Variation::Fixed, 0,
                                                          Width};
}

/// If VGATHER or VSCATTER can do the access. BedrockGatherScatter tells it from
/// the vectors, and has a loop for the others.
static bool hasElementAddresses(const Value *Ptr, const Instruction *Access,
                                unsigned Bits, bool IsStore,
                                const DataLayout &DL) {
  if (!Ptr || !Access)
    return false;
  Variation Whole;
  uint64_t Size = 1;
  while (auto *GEP = dyn_cast<GEPOperator>(Ptr)) {
    for (gep_type_iterator It = gep_type_begin(GEP), End = gep_type_end(GEP);
         It != End; ++It) {
      Variation Index = getVariation(It.getOperand(), *Access);
      TypeSize Step = It.getSequentialElementStride(DL);
      if (Index.Form == Variation::Fixed)
        continue;
      if (Step.isScalable() || Whole.Form == Variation::Any ||
          (Index.Form == Variation::Any && Whole.Form != Variation::Fixed))
        return false;
      Size = Step.getFixedValue();
      Index.Step *= Size;
      // One of two strides that is not known leaves the sum unknown.
      if (Whole.Form == Variation::Series)
        Index.Step = Index.Step && Whole.Step ? Index.Step + Whole.Step : 0;
      Whole = Index;
    }
    Ptr = GEP->getPointerOperand();
  }
  Variation Base = getVariation(Ptr, *Access);
  if (Base.Form == Variation::Any ||
      (Base.Form == Variation::Series && Whole.Form == Variation::Any))
    return !IsStore && Bits == 64;
  if (Base.Form == Variation::Series) {
    if (Whole.Form == Variation::Series)
      Base.Step = Base.Step && Whole.Step ? Base.Step + Whole.Step : 0;
    Whole = Base;
  }
  if (Whole.Form != Variation::Any)
    return !IsStore || uint64_t(std::abs(Whole.Step)) >= Bits / 8;
  // The indices are as wide as the elements.
  if (IsStore)
    return false;
  if (Size == Bits / 8)
    return Bits == 64 || Whole.Bits <= Bits + 1;
  return Bits == 64 || Whole.Bits + Log2_64_Ceil(Size) <= Bits;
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
  // An access for each element, and the registers that they start with.
  case Intrinsic::masked_gather:
  case Intrinsic::masked_scatter: {
    auto *VT = cast<ScalableVectorType>(MICA.getDataType());
    auto Registers = getVectorRegisters(VT);
    if (!Registers ||
        !hasElementAddresses(MICA.getPointer(), MICA.getInst(),
                             DL.getTypeSizeInBits(VT->getElementType()),
                             MICA.getID() == Intrinsic::masked_scatter, DL))
      return InstructionCost::getInvalid();
    return VT->getMinNumElements() * *getVScaleForTuning() + *Registers * 2;
  }
  default:
    return InstructionCost::getInvalid();
  }
}

/// The accesses to the whole group, and a zip of each register for each time
/// that the number of its parts is halved.
InstructionCost BedrockTTIImpl::getInterleavedMemoryOpCost(
    unsigned Opcode, Type *Ty, unsigned Factor, ArrayRef<unsigned> Indices,
    Align Alignment, unsigned AddressSpace, TTI::TargetCostKind CostKind,
    bool UseMaskForCond, bool UseMaskForGaps) const {
  auto *VT = dyn_cast<ScalableVectorType>(Ty);
  if (!VT)
    return BaseT::getInterleavedMemoryOpCost(Opcode, Ty, Factor, Indices,
                                             Alignment, AddressSpace, CostKind,
                                             UseMaskForCond, UseMaskForGaps);
  if (!isPowerOf2_32(Factor) || Factor > 8 || UseMaskForGaps)
    return InstructionCost::getInvalid();
  auto Whole = getVectorRegisters(VT);
  auto Part = getVectorRegisters(ScalableVectorType::get(
      VT->getElementType(), VT->getMinNumElements() / Factor));
  if (!Whole || !Part)
    return InstructionCost::getInvalid();
  InstructionCost Zips = *Part * Factor * Log2_32(Factor);
  return *Whole + Zips + (UseMaskForCond ? Zips : 0);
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
    if (ToBits == 1)
      return InstructionCost::getInvalid();
    return Registers * (Steps + 1);
  }
  // The elements go to 64-bit containers, or come from there.
  case Instruction::FPExt:
  case Instruction::FPTrunc:
    return *From == *To ? Registers : Registers * 2;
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
  case TTI::SK_Splice:
    if (SrcTy->getElementType()->isIntegerTy(1))
      return InstructionCost::getInvalid();
    return *Registers * 3;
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
