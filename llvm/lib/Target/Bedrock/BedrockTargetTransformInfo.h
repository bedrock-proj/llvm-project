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

  // The number of instructions in the loop comes first.
  bool isLSRCostLess(const TTI::LSRCost &A,
                     const TTI::LSRCost &B) const override {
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
