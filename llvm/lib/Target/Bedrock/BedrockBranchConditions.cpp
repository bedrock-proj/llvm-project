//===-- BedrockBranchConditions.cpp - A jump for each comparison ----------===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//
//
// CMPJcc compares and jumps, and a comparison that makes a value takes two
// instructions and a register. The selection of instructions makes a jump for
// each comparison of a branch on an AND or on an OR, but not where the condition
// has both. The checks that the loop vectorizer makes are such conditions: two
// ranges of addresses overlap if each starts before the other ends, and any two
// of the ranges must not. This pass splits these branches.
//
//===----------------------------------------------------------------------===//

#include "Bedrock.h"
#include "llvm/Analysis/LoopInfo.h"
#include "llvm/IR/IRBuilder.h"
#include "llvm/IR/MDBuilder.h"
#include "llvm/IR/PatternMatch.h"
#include "llvm/IR/ProfDataUtils.h"
#include "llvm/InitializePasses.h"

using namespace llvm;
using namespace llvm::PatternMatch;

#define DEBUG_TYPE "bedrock-branch-conditions"
#define PASS_NAME "Bedrock branch conditions"

namespace {

class BedrockBranchConditions : public FunctionPass {
public:
  static char ID;
  BedrockBranchConditions() : FunctionPass(ID) {}

  bool runOnFunction(Function &F) override;
  StringRef getPassName() const override { return PASS_NAME; }
  void getAnalysisUsage(AnalysisUsage &AU) const override {
    AU.addRequired<LoopInfoWrapperPass>();
  }
};

/// An AND or an OR that only one instruction of its block uses.
struct Operation {
  Instruction *I = nullptr;
  Value *LHS = nullptr, *RHS = nullptr;
  bool IsAnd = false;

  Operation(Value *V, const BasicBlock &BB) {
    auto *Inst = dyn_cast<Instruction>(V);
    if (!Inst || Inst->getParent() != &BB || !Inst->hasOneUse())
      return;
    IsAnd = match(Inst, m_LogicalAnd(m_Value(LHS), m_Value(RHS)));
    if (IsAnd || match(Inst, m_LogicalOr(m_Value(LHS), m_Value(RHS))))
      I = Inst;
  }
  explicit operator bool() const { return I; }
};

} // end anonymous namespace

char BedrockBranchConditions::ID = 0;

INITIALIZE_PASS_BEGIN(BedrockBranchConditions, DEBUG_TYPE, PASS_NAME, false,
                      false)
INITIALIZE_PASS_DEPENDENCY(LoopInfoWrapperPass)
INITIALIZE_PASS_END(BedrockBranchConditions, DEBUG_TYPE, PASS_NAME, false,
                    false)

FunctionPass *llvm::createBedrockBranchConditionsPass() {
  return new BedrockBranchConditions();
}

/// If the condition V has the other operation than its user somewhere.
static bool hasOther(Value *V, bool IsAnd, const BasicBlock &BB) {
  Operation O(V, BB);
  return O && (O.IsAnd != IsAnd || hasOther(O.LHS, IsAnd, BB) ||
               hasOther(O.RHS, IsAnd, BB));
}

/// Moves the condition V, and those that only it uses, to a place in another
/// block.
static void moveCondition(Value *V, const BasicBlock &From,
                          BasicBlock::iterator To) {
  auto *I = dyn_cast<Instruction>(V);
  if (!I || I->getParent() != &From || !I->hasOneUse() || isa<PHINode>(I) ||
      !I->getType()->isIntegerTy(1) || I->mayReadOrWriteMemory() ||
      I->mayHaveSideEffects())
    return;
  I->moveBefore(To);
  for (Value *Operand : I->operands())
    moveCondition(Operand, From, I->getIterator());
}

/// Gives the first operand of the condition the branch, and the second one a
/// branch in a new block. Splits these too.
static bool split(BranchInst &Branch) {
  BasicBlock &BB = *Branch.getParent();
  Operation O(Branch.getCondition(), BB);
  if (!O || !hasOther(Branch.getCondition(), O.IsAnd, BB))
    return false;

  BasicBlock *True = Branch.getSuccessor(0), *False = Branch.getSuccessor(1);
  auto *Second = BasicBlock::Create(BB.getContext(), BB.getName() + ".second",
                                    BB.getParent(), BB.getNextNode());
  IRBuilder<> Builder(Second);
  Builder.SetCurrentDebugLocation(Branch.getDebugLoc());
  BranchInst *Next = Builder.CreateCondBr(O.RHS, True, False);
  Branch.setCondition(O.LHS);
  Branch.setSuccessor(O.IsAnd ? 0 : 1, Second);
  O.I->eraseFromParent();
  moveCondition(Next->getCondition(), BB, Next->getIterator());

  // One of the two is now only after the new block, and the other after both.
  (O.IsAnd ? True : False)->replacePhiUsesWith(&BB, Second);
  for (PHINode &Phi : (O.IsAnd ? False : True)->phis())
    Phi.addIncoming(Phi.getIncomingValueForBlock(&BB), Second);

  // As likely as before, with the same share for each of the two jumps.
  uint64_t TrueWeight, FalseWeight;
  if (extractBranchWeights(Branch, TrueWeight, FalseWeight)) {
    auto Set = [](BranchInst &To, uint64_t A, uint64_t B) {
      uint64_t Scale = std::max(A, B) / UINT32_MAX + 1;
      To.setMetadata(LLVMContext::MD_prof, MDBuilder(To.getContext())
                                               .createBranchWeights(A / Scale,
                                                                    B / Scale));
    };
    if (O.IsAnd) {
      Set(Branch, 2 * TrueWeight + FalseWeight, FalseWeight);
      Set(*Next, 2 * TrueWeight, FalseWeight);
    } else {
      Set(Branch, TrueWeight, TrueWeight + 2 * FalseWeight);
      Set(*Next, TrueWeight, 2 * FalseWeight);
    }
  }
  split(Branch);
  split(*Next);
  return true;
}

bool BedrockBranchConditions::runOnFunction(Function &F) {
  if (skipFunction(F))
    return false;
  auto &LI = getAnalysis<LoopInfoWrapperPass>().getLoopInfo();
  SmallVector<BranchInst *> Branches;
  for (BasicBlock &BB : F) {
    auto *Branch = dyn_cast<BranchInst>(BB.getTerminator());
    if (!Branch || !Branch->isConditional() ||
        Branch->getSuccessor(0) == Branch->getSuccessor(1) ||
        Branch->getMetadata(LLVMContext::MD_unpredictable))
      continue;
    // A loop keeps its one jump back.
    if (const Loop *L = LI.getLoopFor(&BB); L && L->isLoopLatch(&BB))
      continue;
    Branches.push_back(Branch);
  }
  bool Changed = false;
  for (BranchInst *Branch : Branches)
    Changed |= split(*Branch);
  return Changed;
}
