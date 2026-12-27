//===-- BedrockLoopBound.cpp - Bounds of loops for IJcc -------------------===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//
//
// IJcc increments an index and compares it with a register. This pass gives that
// shape to a loop that increments an index from a constant to a constant: it
// takes the bound to a register before the loop and compares the new index with
// it. The register allocator can still make the constant again in the loop when
// it has no register for the bound.
//
//===----------------------------------------------------------------------===//

#include "Bedrock.h"
#include "llvm/Analysis/LoopInfo.h"
#include "llvm/Analysis/ScalarEvolution.h"
#include "llvm/Analysis/ScalarEvolutionExpressions.h"
#include "llvm/IR/IRBuilder.h"
#include "llvm/IR/IntrinsicInst.h"
#include "llvm/IR/PatternMatch.h"
#include "llvm/InitializePasses.h"
#include "llvm/Transforms/Utils/Local.h"

using namespace llvm;
using namespace llvm::PatternMatch;

#define DEBUG_TYPE "bedrock-loop-bound"
#define PASS_NAME "Bedrock loop bound"

namespace {

class BedrockLoopBound : public FunctionPass {
public:
  static char ID;
  BedrockLoopBound() : FunctionPass(ID) {}

  bool runOnFunction(Function &F) override;
  StringRef getPassName() const override { return PASS_NAME; }
  void getAnalysisUsage(AnalysisUsage &AU) const override {
    AU.addRequired<LoopInfoWrapperPass>();
    AU.addRequired<ScalarEvolutionWrapperPass>();
    AU.setPreservesCFG();
  }
};

} // end anonymous namespace

char BedrockLoopBound::ID = 0;

INITIALIZE_PASS_BEGIN(BedrockLoopBound, DEBUG_TYPE, PASS_NAME, false, false)
INITIALIZE_PASS_DEPENDENCY(LoopInfoWrapperPass)
INITIALIZE_PASS_DEPENDENCY(ScalarEvolutionWrapperPass)
INITIALIZE_PASS_END(BedrockLoopBound, DEBUG_TYPE, PASS_NAME, false, false)

FunctionPass *llvm::createBedrockLoopBoundPass() {
  return new BedrockLoopBound();
}

static bool boundInRegister(Loop &L, ScalarEvolution &SE) {
  BasicBlock *Latch = L.getLoopLatch();
  BasicBlock *Preheader = L.getLoopPreheader();
  if (!Latch || !Preheader || !L.isLoopExiting(Latch))
    return false;
  auto *Jump = dyn_cast<BranchInst>(Latch->getTerminator());
  if (!Jump)
    return false;
  auto *Compare = dyn_cast<ICmpInst>(Jump->getCondition());
  if (!Compare || !Compare->hasOneUse() ||
      !isa<ConstantInt>(Compare->getOperand(1)))
    return false;

  for (PHINode &Phi : L.getHeader()->phis()) {
    auto *Ty = dyn_cast<IntegerType>(Phi.getType());
    if (!Ty || (Ty->getBitWidth() != 32 && Ty->getBitWidth() != 64))
      continue;
    auto *Next = dyn_cast<Instruction>(Phi.getIncomingValueForBlock(Latch));
    auto *Start = dyn_cast<ConstantInt>(Phi.getIncomingValueForBlock(Preheader));
    if (!Next || !Start || !match(Next, m_Add(m_Specific(&Phi), m_One())) ||
        (Compare->getOperand(0) != &Phi && Compare->getOperand(0) != Next))
      continue;
    auto *Count = dyn_cast<SCEVConstant>(SE.getExitCount(&L, Latch));
    if (!Count || Count->getAPInt().getActiveBits() > Ty->getBitWidth())
      return false;

    // The jump leaves the loop exactly when the new index has this value.
    APInt End = Start->getValue() +
                Count->getAPInt().zextOrTrunc(Ty->getBitWidth()) + 1;
    Value *Bound = IRBuilder<>(Preheader->getTerminator())
                       .CreateIntrinsic(Intrinsic::start_loop_iterations, {Ty},
                                        {ConstantInt::get(Ty, End)});
    auto Pred = L.contains(Jump->getSuccessor(0)) ? ICmpInst::ICMP_NE
                                                  : ICmpInst::ICMP_EQ;
    // The addition can now overflow where its result was not used.
    Next->dropPoisonGeneratingFlags();
    Jump->setCondition(IRBuilder<>(Jump).CreateICmp(Pred, Next, Bound));
    RecursivelyDeleteTriviallyDeadInstructions(Compare);
    SE.forgetLoop(&L);
    return true;
  }
  return false;
}

bool BedrockLoopBound::runOnFunction(Function &F) {
  if (skipFunction(F))
    return false;
  auto &LI = getAnalysis<LoopInfoWrapperPass>().getLoopInfo();
  auto &SE = getAnalysis<ScalarEvolutionWrapperPass>().getSE();
  bool Changed = false;
  for (Loop *L : LI.getLoopsInPreorder())
    Changed |= boundInRegister(*L, SE);
  return Changed;
}
