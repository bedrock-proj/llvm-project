//===-- BedrockTargetTransformInfo.h - Bedrock costs ---------- -*- C++ -*-===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//

#ifndef LLVM_LIB_TARGET_BEDROCK_BEDROCKTARGETTRANSFORMINFO_H
#define LLVM_LIB_TARGET_BEDROCK_BEDROCKTARGETTRANSFORMINFO_H

#include "BedrockSubtarget.h"
#include "BedrockTargetMachine.h"
#include "llvm/CodeGen/BasicTTIImpl.h"

namespace llvm {

/// The costs that follow from which operations are legal.
class BedrockTTIImpl final : public BasicTTIImplBase<BedrockTTIImpl> {
  using BaseT = BasicTTIImplBase<BedrockTTIImpl>;
  using TTI = TargetTransformInfo;
  friend BaseT;

  const BedrockSubtarget *ST;
  const BedrockTargetLowering *TLI;

  const BedrockSubtarget *getST() const { return ST; }
  const BedrockTargetLowering *getTLI() const { return TLI; }

public:
  BedrockTTIImpl(const BedrockTargetMachine *TM, const Function &F)
      : BaseT(TM, F.getDataLayout()), ST(TM->getSubtargetImpl(F)),
        TLI(ST->getTargetLowering()) {}

  // An access holds the displacement of a field, but only in the block that
  // makes the address. Where other blocks use the address, a copy of the block
  // gives each of them another address to merge, so the address has a cost.
  InstructionCost getInstructionCost(const User *U,
                                     ArrayRef<const Value *> Operands,
                                     TTI::TargetCostKind Cost) const override {
    if (auto *GEP = dyn_cast<GetElementPtrInst>(U))
      if (Cost == TTI::TCK_SizeAndLatency && GEP->getParent() &&
          GEP->isUsedOutsideOfBlock(GEP->getParent()))
        return TTI::TCC_Basic;
    return BaseT::getInstructionCost(U, Operands, Cost);
  }

  /// The registers of the vector Ty, or nothing where an operation has no
  /// instruction for its elements.
  std::optional<InstructionCost> getVectorRegisters(Type *Ty) const;

  TypeSize getRegisterBitWidth(TTI::RegisterKind K) const override {
    if (K == TTI::RGK_ScalableVector)
      return TypeSize::getScalable(ST->hasVECTOR() ? 128 : 0);
    // The length of a vector is known only when the program runs.
    if (K == TTI::RGK_FixedWidthVector && ST->hasVECTOR())
      return TypeSize::getFixed(0);
    return BaseT::getRegisterBitWidth(K);
  }
  enum RegisterClass { GeneralRC, VectorRC, PredicateRC, FloatRC };
  unsigned getRegisterClassForType(bool Vector,
                                   Type *Ty = nullptr) const override {
    if (Vector)
      return Ty && Ty->getScalarType()->isIntegerTy(1) ? PredicateRC : VectorRC;
    return Ty && (Ty->isFloatTy() || Ty->isDoubleTy()) ? FloatRC : GeneralRC;
  }
  const char *getRegisterClassName(unsigned ClassID) const override {
    static const char *const Names[] = {"Bedrock::GeneralRC",
                                        "Bedrock::VectorRC",
                                        "Bedrock::PredicateRC",
                                        "Bedrock::FloatRC"};
    return Names[ClassID];
  }
  unsigned getNumberOfRegisters(unsigned ClassID) const override {
    switch (ClassID) {
    case VectorRC:
      return ST->hasVECTOR() ? 32 : 0;
    case PredicateRC:
      // Spills of vectors use one.
      return ST->hasVECTOR() ? 15 : 0;
    default:
      return 16;
    }
  }
  // A loop with more vectors than registers is slower and larger than with
  // shorter vectors, or none.
  bool shouldConsiderVectorizationRegPressure() const override {
    return ST->hasVECTOR();
  }
  bool supportsScalableVectors() const override { return ST->hasVECTOR(); }
  bool enableScalableVectorization() const override { return ST->hasVECTOR(); }
  std::optional<unsigned> getMaxVScale() const override {
    return ST->hasVECTOR() ? std::optional(16) : std::nullopt;
  }
  std::optional<unsigned> getVScaleForTuning() const override {
    return ST->hasVECTOR() ? std::optional(1) : std::nullopt;
  }
  bool isVScaleKnownToBeAPowerOfTwo() const override { return true; }
  bool isElementTypeLegalForScalableVector(Type *Ty) const override;
  bool isLegalMaskedLoad(Type *Ty, Align Alignment, unsigned AddressSpace,
                         TTI::MaskKind MaskKind) const override {
    // The loop vectorizer asks for the type of an element.
    if (!Ty->isVectorTy())
      return isElementTypeLegalForScalableVector(Ty);
    return getVectorRegisters(Ty).has_value();
  }
  bool isLegalMaskedStore(Type *Ty, Align Alignment, unsigned AddressSpace,
                          TTI::MaskKind MaskKind) const override {
    return isLegalMaskedLoad(Ty, Alignment, AddressSpace, MaskKind);
  }

  // BedrockGatherScatter does any of them, and the cost says which are good.
  bool isLegalMaskedGather(Type *Ty, Align Alignment) const override {
    return !isa<FixedVectorType>(Ty) &&
           isElementTypeLegalForScalableVector(Ty->getScalarType());
  }
  bool isLegalMaskedScatter(Type *Ty, Align Alignment) const override {
    return isLegalMaskedGather(Ty, Alignment);
  }
  bool enableInterleavedAccessVectorization() const override {
    return ST->hasVECTOR();
  }
  bool enableMaskedInterleavedAccessVectorization() const override {
    return ST->hasVECTOR();
  }

  // PLOOP makes the mask of an iteration, so no scalar loop follows for the
  // elements that do not fill a vector.
  bool preferPredicateOverEpilogue(TailFoldingInfo *TFI) const override {
    return ST->hasVECTOR();
  }
  // The work before a loop is more than what so few iterations can save. RISC-V
  // and SVE have the same limit.
  unsigned getMinTripCountTailFoldingThreshold() const override {
    return ST->hasVECTOR() ? 5 : 0;
  }
  TailFoldingStyle
  getPreferredTailFoldingStyle(bool IVUpdateMayOverflow) const override {
    if (!ST->hasVECTOR())
      return TailFoldingStyle::None;
    return IVUpdateMayOverflow
               ? TailFoldingStyle::DataAndControlFlowWithoutRuntimeCheck
               : TailFoldingStyle::DataAndControlFlow;
  }
  bool enableOrderedReductions() const override {
    return ST->hasVECTORFP();
  }
  bool preferPredicatedReductionSelect() const override {
    return ST->hasVECTOR();
  }

  bool isProfitableToSinkOperands(Instruction *I,
                                  SmallVectorImpl<Use *> &Ops) const override;
  bool shouldExpandReduction(const IntrinsicInst *II) const override;
  bool isLegalToVectorizeReduction(const RecurrenceDescriptor &Reduction,
                                   ElementCount VF) const override;

  InstructionCost getArithmeticInstrCost(
      unsigned Opcode, Type *Ty, TTI::TargetCostKind CostKind,
      TTI::OperandValueInfo Op1Info = {TTI::OK_AnyValue, TTI::OP_None},
      TTI::OperandValueInfo Op2Info = {TTI::OK_AnyValue, TTI::OP_None},
      ArrayRef<const Value *> Args = {},
      const Instruction *CxtI = nullptr) const override;
  // A phi takes no instruction.
  InstructionCost
  getCFInstrCost(unsigned Opcode, TTI::TargetCostKind CostKind,
                 const Instruction *I = nullptr) const override {
    return Opcode == Instruction::PHI
               ? InstructionCost(0)
               : BaseT::getCFInstrCost(Opcode, CostKind, I);
  }
  InstructionCost getMemoryOpCost(
      unsigned Opcode, Type *Src, Align Alignment, unsigned AddressSpace,
      TTI::TargetCostKind CostKind,
      TTI::OperandValueInfo OpInfo = {TTI::OK_AnyValue, TTI::OP_None},
      const Instruction *I = nullptr) const override;
  InstructionCost
  getIntrinsicInstrCost(const IntrinsicCostAttributes &ICA,
                        TTI::TargetCostKind CostKind) const override;
  InstructionCost
  getMemIntrinsicInstrCost(const MemIntrinsicCostAttributes &MICA,
                           TTI::TargetCostKind CostKind) const override;
  InstructionCost getInterleavedMemoryOpCost(
      unsigned Opcode, Type *Ty, unsigned Factor, ArrayRef<unsigned> Indices,
      Align Alignment, unsigned AddressSpace, TTI::TargetCostKind CostKind,
      bool UseMaskForCond, bool UseMaskForGaps) const override;
  InstructionCost getCastInstrCost(unsigned Opcode, Type *Dst, Type *Src,
                                   TTI::CastContextHint CCH,
                                   TTI::TargetCostKind CostKind,
                                   const Instruction *I = nullptr) const override;
  InstructionCost getShuffleCost(TTI::ShuffleKind Kind, VectorType *DstTy,
                                 VectorType *SrcTy, ArrayRef<int> Mask,
                                 TTI::TargetCostKind CostKind, int Index,
                                 VectorType *SubTp,
                                 ArrayRef<const Value *> Args = {},
                                 const Instruction *CxtI = nullptr) const override;
  InstructionCost
  getArithmeticReductionCost(unsigned Opcode, VectorType *Ty,
                             std::optional<FastMathFlags> FMF,
                             TTI::TargetCostKind CostKind) const override;
  InstructionCost
  getMinMaxReductionCost(Intrinsic::ID IID, VectorType *Ty, FastMathFlags FMF,
                         TTI::TargetCostKind CostKind) const override;

  // The number of instructions in the loop comes first. A sum of two registers
  // that both stay takes a move and an addition.
  bool isLSRCostLess(const TTI::LSRCost &A,
                     const TTI::LSRCost &B) const override {
    if (ST->hasVECTOR() &&
        A.Insns + A.NumBaseAdds != B.Insns + B.NumBaseAdds)
      return A.Insns + A.NumBaseAdds < B.Insns + B.NumBaseAdds;
    return std::tie(A.Insns, A.NumRegs, A.AddRecCost, A.NumIVMuls,
                    A.NumBaseAdds, A.ScaleCost, A.ImmCost, A.SetupCost) <
           std::tie(B.Insns, B.NumRegs, B.AddRecCost, B.NumIVMuls,
                    B.NumBaseAdds, B.ScaleCost, B.ImmCost, B.SetupCost);
  }

  // A new step in the loop can save one instruction after it. Such a solution
  // costs a register and work in each iteration.
  bool shouldDropLSRSolutionIfLessProfitable() const override { return true; }

  bool isHardwareLoopProfitable(Loop *L, ScalarEvolution &SE,
                                AssumptionCache &AC, TargetLibraryInfo *LibInfo,
                                HardwareLoopInfo &Info) const override;

  // BedrockAddressUpdate lets accesses step their addresses.
  bool isIndexedLoadLegal(TTI::MemIndexedMode Mode, Type *Ty) const override {
    return Mode == TTI::MIM_PostInc && (Ty->isIntegerTy() || Ty->isPointerTy());
  }
  bool isIndexedStoreLegal(TTI::MemIndexedMode Mode, Type *Ty) const override {
    return isIndexedLoadLegal(Mode, Ty);
  }
};

} // namespace llvm

#endif // LLVM_LIB_TARGET_BEDROCK_BEDROCKTARGETTRANSFORMINFO_H
