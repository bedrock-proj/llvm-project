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
