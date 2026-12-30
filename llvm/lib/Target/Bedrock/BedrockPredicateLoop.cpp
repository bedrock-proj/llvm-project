//===-- BedrockPredicateLoop.cpp - Vector loops that end with PLOOP -------===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//
//
// The loop vectorizer gives each iteration of a loop a mask of the elements
// that it handles, and leaves the loop when the next mask has no element. PLOOP
// makes the mask from the number of elements that remain, and jumps while there
// are any. This pass gives the loop a header that does only that:
//
//   preheader -> header: PLOOP -> body -> header
//                              -> exit
//
// The block placement puts the header after the body, so PLOOP is the only jump
// of an iteration.
//
//===----------------------------------------------------------------------===//

#include "Bedrock.h"
#include "llvm/ADT/MapVector.h"
#include "llvm/Analysis/LoopInfo.h"
#include "llvm/Analysis/ScalarEvolution.h"
#include "llvm/Analysis/ScalarEvolutionExpressions.h"
#include "llvm/IR/IRBuilder.h"
#include "llvm/IR/IntrinsicInst.h"
#include "llvm/IR/IntrinsicsBedrock.h"
#include "llvm/IR/PatternMatch.h"
#include "llvm/InitializePasses.h"
#include "llvm/Transforms/Utils.h"
#include "llvm/Transforms/Utils/Local.h"

using namespace llvm;
using namespace llvm::PatternMatch;

#define DEBUG_TYPE "bedrock-predicate-loop"
#define PASS_NAME "Bedrock predicate loop"

namespace {

class BedrockPredicateLoop : public FunctionPass {
public:
  static char ID;
  BedrockPredicateLoop() : FunctionPass(ID) {}

  bool runOnFunction(Function &F) override;
  StringRef getPassName() const override { return PASS_NAME; }
  void getAnalysisUsage(AnalysisUsage &AU) const override {
    AU.addRequiredID(LoopSimplifyID);
    AU.addRequired<LoopInfoWrapperPass>();
    AU.addRequired<ScalarEvolutionWrapperPass>();
  }
};

/// A loop whose masks PLOOP can make.
struct PredicateLoop {
  Loop *L;
  PHINode *Mask;
  IntrinsicInst *NextMask;
  BasicBlock *Exit;
};

} // end anonymous namespace

char BedrockPredicateLoop::ID = 0;

INITIALIZE_PASS_BEGIN(BedrockPredicateLoop, DEBUG_TYPE, PASS_NAME, false, false)
INITIALIZE_PASS_DEPENDENCY(LoopSimplify)
INITIALIZE_PASS_DEPENDENCY(LoopInfoWrapperPass)
INITIALIZE_PASS_DEPENDENCY(ScalarEvolutionWrapperPass)
INITIALIZE_PASS_END(BedrockPredicateLoop, DEBUG_TYPE, PASS_NAME, false, false)

FunctionPass *llvm::createBedrockPredicateLoopPass() {
  return new BedrockPredicateLoop();
}

/// If Next is the mask of the elements that follow those of the index Index,
/// for Count elements and Step elements in each iteration.
static bool isNextMask(const IntrinsicInst &Next, const SCEVAddRecExpr *Index,
                       Value *Count, const SCEV *Step, ScalarEvolution &SE) {
  const SCEV *From = SE.getSCEV(Next.getArgOperand(0));
  Value *To = Next.getArgOperand(1);
  if (To == Count)
    return From == Index->getPostIncExpr(SE);
  // The vectorizer takes the step from the count where the index can overflow.
  Value *Less;
  if (From != Index ||
      !(match(To, m_Intrinsic<Intrinsic::usub_sat>(m_Specific(Count),
                                                   m_Value(Less))) ||
        match(To, m_Select(m_SpecificICmp(ICmpInst::ICMP_UGT, m_Specific(Count),
                                          m_Value(Less)),
                           m_Sub(m_Specific(Count), m_Deferred(Less)),
                           m_Zero()))))
    return false;
  return SE.getSCEV(Less) == Step;
}

/// The number of elements that the first mask and the next ones are made of.
/// The first is a constant where the count is known to fill a vector.
static Value *getCount(const PHINode &Mask, const BasicBlock *Preheader,
                       const IntrinsicInst &NextMask) {
  Value *First = Mask.getIncomingValueForBlock(Preheader);
  if (auto *II = dyn_cast<IntrinsicInst>(First))
    return II->getIntrinsicID() == Intrinsic::get_active_lane_mask &&
                   match(II->getArgOperand(0), m_Zero())
               ? II->getArgOperand(1)
               : nullptr;
  return match(First, m_AllOnes()) ? NextMask.getArgOperand(1) : nullptr;
}

static bool isUsedOutside(const Instruction &I, const Loop &L) {
  return any_of(I.users(), [&](const User *U) {
    return !L.contains(cast<Instruction>(U));
  });
}

/// If V has no element where Mask has none.
static bool isWithin(Value *V, const PHINode &Mask) {
  Value *X, *Y;
  if (match(V, m_VecReverse(m_Value(X))))
    return isWithin(X, Mask);
  if (match(V, m_LogicalAnd(m_Value(X), m_Value(Y))))
    return isWithin(X, Mask) || isWithin(Y, Mask);
  if (auto *II = dyn_cast<IntrinsicInst>(V);
      II && Intrinsic::getInterleaveIntrinsicID(II->arg_size()) ==
                II->getIntrinsicID())
    return all_of(II->args(),
                  [&](Value *Part) { return isWithin(Part, Mask); });
  return V == &Mask;
}

/// The mask of the elements that I writes, if it writes nothing else.
static Value *getWrittenMask(const Instruction &I) {
  auto *II = dyn_cast<IntrinsicInst>(&I);
  if (!II)
    return nullptr;
  switch (II->getIntrinsicID()) {
  case Intrinsic::masked_store:
    return II->getArgOperand(2);
  case Intrinsic::bedrock_scatter_stride:
    return II->getArgOperand(3);
  case Intrinsic::bedrock_scatter_index:
    return II->getArgOperand(4);
  default:
    return nullptr;
  }
}

/// If an iteration whose mask has no element changes nothing: it only writes
/// elements of the mask, and no other value of the loop is used after it.
static bool doesNothingWithoutElement(const Loop &L, const PHINode &Mask) {
  for (const BasicBlock *BB : L.blocks())
    for (const Instruction &I : *BB) {
      if (&I != &Mask && isUsedOutside(I, L))
        return false;
      if (!I.mayHaveSideEffects())
        continue;
      Value *Written = getWrittenMask(I);
      if (!Written || !isWithin(Written, Mask))
        return false;
    }
  return true;
}

static std::optional<PredicateLoop> findMasks(Loop &L, ScalarEvolution &SE) {
  BasicBlock *Latch = L.getLoopLatch();
  BasicBlock *Preheader = L.getLoopPreheader();
  if (!Latch || !Preheader || L.getExitingBlock() != Latch)
    return std::nullopt;
  auto *Jump = dyn_cast<BranchInst>(Latch->getTerminator());
  if (!Jump || !Jump->isConditional())
    return std::nullopt;
  bool StaysIfTrue = L.contains(Jump->getSuccessor(0));
  Value *Condition = Jump->getCondition(), *Next;
  if (!StaysIfTrue && !match(Condition, m_Not(m_Value(Condition))))
    return std::nullopt;
  if (!match(Condition, m_ExtractElt(m_Value(Next), m_Zero())))
    return std::nullopt;
  auto *NextMask = dyn_cast<IntrinsicInst>(Next);
  if (!NextMask ||
      NextMask->getIntrinsicID() != Intrinsic::get_active_lane_mask)
    return std::nullopt;
  auto *Ty = dyn_cast<ScalableVectorType>(NextMask->getType());
  if (!Ty || !is_contained({2u, 4u, 8u, 16u}, Ty->getMinNumElements()) ||
      NextMask->getArgOperand(0)->getType()->getIntegerBitWidth() > 64)
    return std::nullopt;

  for (PHINode &Mask : L.getHeader()->phis()) {
    if (Mask.getIncomingValueForBlock(Latch) != NextMask)
      continue;
    Value *Count = getCount(Mask, Preheader, *NextMask);
    if (!Count)
      return std::nullopt;
    const SCEV *Step =
        SE.getElementCount(Count->getType(), Ty->getElementCount());
    // The first iteration runs with no element too, but not after this pass.
    if (!SE.isLoopEntryGuardedByCond(&L, ICmpInst::ICMP_NE, SE.getSCEV(Count),
                                     SE.getZero(Count->getType())) &&
        !doesNothingWithoutElement(L, Mask))
      return std::nullopt;
    if (isa<Constant>(Mask.getIncomingValueForBlock(Preheader)) &&
        !SE.isKnownPredicate(ICmpInst::ICMP_UGE, SE.getSCEV(Count), Step))
      return std::nullopt;
    for (PHINode &Phi : L.getHeader()->phis()) {
      if (Phi.getType() != Count->getType())
        continue;
      auto *Index = dyn_cast<SCEVAddRecExpr>(SE.getSCEV(&Phi));
      if (Index && Index->getLoop() == &L && Index->isAffine() &&
          Index->getStart()->isZero() &&
          Index->getStepRecurrence(SE) == Step &&
          isNextMask(*NextMask, Index, Count, Step, SE))
        return PredicateLoop{&L, &Mask, NextMask,
                             Jump->getSuccessor(StaysIfTrue)};
    }
  }
  return std::nullopt;
}

/// Finds what each value of the loop is at the exit: the mask, the value that a
/// phi of the header takes from the last iteration, or, with no phi, another.
static void findExitValues(const PredicateLoop &P,
                           MapVector<Instruction *, PHINode *> &Values) {
  BasicBlock *Latch = P.L->getLoopLatch();
  for (BasicBlock *BB : P.L->blocks())
    for (Instruction &I : *BB) {
      if (!isUsedOutside(I, *P.L))
        continue;
      PHINode *From = nullptr;
      if (&I == P.Mask)
        From = P.Mask;
      else if (&I != P.NextMask)
        for (PHINode &Phi : P.L->getHeader()->phis())
          if (Phi.getIncomingValueForBlock(Latch) == &I)
            From = &Phi;
      Values[&I] = From;
    }
}

static bool usePLOOP(const PredicateLoop &P) {
  MapVector<Instruction *, PHINode *> ExitValues;
  findExitValues(P, ExitValues);
  BasicBlock *Body = P.L->getHeader(), *Latch = P.L->getLoopLatch();
  BasicBlock *Preheader = P.L->getLoopPreheader();
  Value *Elements = getCount(*P.Mask, Preheader, *P.NextMask);
  // PLOOP does not make the next mask at the exit.
  if (ExitValues.contains(P.NextMask))
    return false;
  SmallPtrSet<BasicBlock *, 8> InLoop(P.L->block_begin(), P.L->block_end());
  LLVMContext &Context = Body->getContext();
  Type *I64 = Type::getInt64Ty(Context);
  auto *Header =
      BasicBlock::Create(Context, "predicate", Body->getParent(), Body);

  Value *First = P.Mask->getIncomingValueForBlock(Preheader);
  Value *Count = IRBuilder<>(Preheader->getTerminator())
                     .CreateZExt(Elements, I64);
  IRBuilder<> Builder(Header);
  Builder.SetCurrentDebugLocation(Latch->getTerminator()->getDebugLoc());
  auto *Remaining = Builder.CreatePHI(I64, 2, "remaining");
  auto *Offset = Builder.CreatePHI(I64, 2, "offset");
  auto *Previous = Builder.CreatePHI(P.Mask->getType(), 2, "previous");

  // The phis go to the new header, and the body uses their values from there.
  DenseMap<PHINode *, Value *> Moved;
  for (PHINode &Phi : make_early_inc_range(Body->phis()))
    if (&Phi != P.Mask) {
      Phi.moveBefore(*Header, Header->getFirstNonPHIIt());
      Moved[&Phi] = &Phi;
    }
  // Another value goes to the exit through a phi of its own.
  DenseMap<Instruction *, PHINode *> Last;
  for (auto [Value, Phi] : ExitValues)
    if (!Phi) {
      PHINode *New = Builder.CreatePHI(Value->getType(), 2, "last");
      New->addIncoming(PoisonValue::get(Value->getType()), Preheader);
      New->addIncoming(Value, Latch);
      Last[Value] = New;
    }
  Value *Loop = Builder.CreateIntrinsic(Intrinsic::bedrock_ploop,
                                        {P.Mask->getType()},
                                        {Remaining, Offset, Previous});
  Value *Mask = Builder.CreateExtractValue(Loop, 2, "mask");
  Moved[P.Mask] = Mask;
  Remaining->addIncoming(Count, Preheader);
  Remaining->addIncoming(Builder.CreateExtractValue(Loop, 0), Latch);
  Offset->addIncoming(Builder.getInt64(0), Preheader);
  Offset->addIncoming(Builder.CreateExtractValue(Loop, 1), Latch);
  Previous->addIncoming(PoisonValue::get(Mask->getType()), Preheader);
  Previous->addIncoming(Mask, Latch);
  Builder.CreateCondBr(Builder.CreateICmpNE(Remaining, Builder.getInt64(0)),
                       Body, P.Exit);

  // The loop is left from the new header. PLOOP keeps the last mask there.
  for (auto [Value, Phi] : ExitValues)
    Value->replaceUsesWithIf(Phi ? Moved[Phi] : Last[Value], [&](Use &U) {
      auto *User = cast<Instruction>(U.getUser());
      return User->getParent() != Header && !InLoop.contains(User->getParent());
    });
  P.Exit->replacePhiUsesWith(Latch, Header);
  P.Mask->replaceAllUsesWith(Mask);

  Instruction *Jump = Latch->getTerminator();
  auto *Back = BranchInst::Create(Header, Jump->getIterator());
  Back->copyMetadata(*Jump, {LLVMContext::MD_loop, LLVMContext::MD_dbg});
  auto *Condition = Jump->getOperand(0);
  Jump->eraseFromParent();
  Preheader->getTerminator()->replaceSuccessorWith(Body, Header);
  P.Mask->eraseFromParent();
  RecursivelyDeleteTriviallyDeadInstructions(Condition);
  RecursivelyDeleteTriviallyDeadInstructions(First);
  return true;
}

bool BedrockPredicateLoop::runOnFunction(Function &F) {
  if (skipFunction(F))
    return false;
  auto &LI = getAnalysis<LoopInfoWrapperPass>().getLoopInfo();
  auto &SE = getAnalysis<ScalarEvolutionWrapperPass>().getSE();
  // The change to a loop leaves the blocks and the masks of the others alone.
  SmallVector<PredicateLoop> Loops;
  for (Loop *L : LI.getLoopsInPreorder())
    if (L->isInnermost())
      if (std::optional<PredicateLoop> P = findMasks(*L, SE))
        Loops.push_back(*P);
  bool Changed = false;
  for (const PredicateLoop &P : Loops)
    Changed |= usePLOOP(P);
  return Changed;
}
