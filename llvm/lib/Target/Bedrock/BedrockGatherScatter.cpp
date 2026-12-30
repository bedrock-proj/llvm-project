//===-- BedrockGatherScatter.cpp - Accesses to elements that are apart ----===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//
//
// VGATHER and VSCATTER take the addresses of their elements from a base with a
// stride, or from a base and indices as wide as the elements. This pass finds
// which of them the addresses of a masked gather or scatter fit. A loop over the
// elements does what fits neither.
//
// VSCATTER stores its elements in any order, and a masked scatter in order. So
// it only does a scatter whose elements are known not to overlap.
//
// The first element of a series is a number of its own, so that a loop needs no
// vector for it.
//
//===----------------------------------------------------------------------===//

#include "Bedrock.h"
#include "llvm/ADT/DenseMap.h"
#include "llvm/Analysis/InstSimplifyFolder.h"
#include "llvm/Analysis/ValueTracking.h"
#include "llvm/Analysis/VectorUtils.h"
#include "llvm/IR/GetElementPtrTypeIterator.h"
#include "llvm/IR/IRBuilder.h"
#include "llvm/IR/IntrinsicInst.h"
#include "llvm/IR/IntrinsicsBedrock.h"
#include "llvm/IR/PatternMatch.h"
#include "llvm/InitializePasses.h"
#include "llvm/Transforms/Utils/BasicBlockUtils.h"
#include "llvm/Transforms/Utils/Local.h"

using namespace llvm;
using namespace llvm::PatternMatch;

#define DEBUG_TYPE "bedrock-gather-scatter"
#define PASS_NAME "Bedrock gather and scatter"

namespace {

using BuilderTy = IRBuilder<InstSimplifyFolder>;

/// The vector whose element I is Start + I * Stride. The start of a vector of
/// addresses is an address.
struct Series {
  Value *Start = nullptr;
  Value *Stride = nullptr;
};

/// The operands of a masked gather or scatter.
struct Access {
  IntrinsicInst *II;
  VectorType *Ty;
  Value *Stored; // Null for a gather.
  Value *Addresses;
  Value *Mask;
  Align Alignment;

  explicit Access(IntrinsicInst *II);
};

class BedrockGatherScatter : public FunctionPass {
  const DataLayout *DL = nullptr;
  DenseMap<Value *, Series> Known;

  bool isSeries(Value *V, SmallPtrSetImpl<PHINode *> &Phis) const;
  bool isSeries(Value *V) const {
    SmallPtrSet<PHINode *, 4> Phis;
    return isSeries(V, Phis);
  }
  Series getSeries(Value *V);
  Series makeSeries(Value *V);
  Value *useStride(const Access &A, BuilderTy &Builder);
  Value *useIndices(const Access &A, BuilderTy &Builder);
  void useLoop(const Access &A);

public:
  static char ID;
  BedrockGatherScatter() : FunctionPass(ID) {}

  bool runOnFunction(Function &F) override;
  StringRef getPassName() const override { return PASS_NAME; }
};

} // end anonymous namespace

char BedrockGatherScatter::ID = 0;

INITIALIZE_PASS(BedrockGatherScatter, DEBUG_TYPE, PASS_NAME, false, false)

FunctionPass *llvm::createBedrockGatherScatterPass() {
  return new BedrockGatherScatter();
}

Access::Access(IntrinsicInst *II) : II(II) {
  bool IsGather = II->getIntrinsicID() == Intrinsic::masked_gather;
  Stored = IsGather ? nullptr : II->getArgOperand(0);
  Ty = cast<VectorType>(IsGather ? II->getType() : Stored->getType());
  unsigned Address = IsGather ? 0 : 1;
  Addresses = II->getArgOperand(Address);
  Alignment = II->getParamAlign(Address).valueOrOne();
  Mask = II->getArgOperand(Address + 1);
}

//===----------------------------------------------------------------------===//
// Series.
//===----------------------------------------------------------------------===//

/// If V is a series. Addition, subtraction and multiplication by one number are
/// exact at the width of the elements.
bool BedrockGatherScatter::isSeries(Value *V,
                                    SmallPtrSetImpl<PHINode *> &Phis) const {
  if (getSplatValue(V) || match(V, m_Intrinsic<Intrinsic::stepvector>()))
    return true;
  auto *I = dyn_cast<Instruction>(V);
  if (!I)
    return false;
  if (auto *Phi = dyn_cast<PHINode>(I)) {
    BinaryOperator *Next;
    Value *Start, *Step;
    return Phis.insert(Phi).second && Phi->getType()->isIntOrIntVectorTy() &&
           matchSimpleRecurrence(Phi, Next, Start, Step) &&
           Next->getOpcode() == Instruction::Add && getSplatValue(Step) &&
           isSeries(Start, Phis);
  }
  if (auto *GEP = dyn_cast<GetElementPtrInst>(I)) {
    for (gep_type_iterator It = gep_type_begin(GEP), End = gep_type_end(GEP);
         It != End; ++It) {
      Value *Index = It.getOperand();
      if (!Index->getType()->isVectorTy())
        continue;
      // A narrower index can wrap around before it is extended.
      if (!getSplatValue(Index) &&
          (Index->getType()->getScalarSizeInBits() != 64 ||
           It.getSequentialElementStride(*DL).isScalable()))
        return false;
      if (!isSeries(Index, Phis))
        return false;
    }
    Value *Base = GEP->getPointerOperand();
    return !Base->getType()->isVectorTy() || isSeries(Base, Phis);
  }
  switch (I->getOpcode()) {
  case Instruction::Or:
    if (!cast<PossiblyDisjointInst>(I)->isDisjoint())
      return false;
    [[fallthrough]];
  case Instruction::Add:
  case Instruction::Sub:
    return isSeries(I->getOperand(0), Phis) && isSeries(I->getOperand(1), Phis);
  // The inverse of X is -1 - X.
  case Instruction::Xor:
    return match(I->getOperand(1), m_AllOnes()) &&
           isSeries(I->getOperand(0), Phis);
  case Instruction::Mul:
    if (getSplatValue(I->getOperand(0)))
      return isSeries(I->getOperand(1), Phis);
    [[fallthrough]];
  case Instruction::Shl:
    return getSplatValue(I->getOperand(1)) && isSeries(I->getOperand(0), Phis);
  default:
    return false;
  }
}

Series BedrockGatherScatter::getSeries(Value *V) {
  auto It = Known.find(V);
  if (It != Known.end())
    return It->second;
  Series S = makeSeries(V);
  Known[V] = S;
  return S;
}

Series BedrockGatherScatter::makeSeries(Value *V) {
  Type *Ty = V->getType()->getScalarType();
  Type *StrideTy = Ty->isPointerTy() ? DL->getIndexType(Ty) : Ty;
  if (Value *Element = getSplatValue(V))
    return {Element, ConstantInt::get(StrideTy, 0)};
  if (match(V, m_Intrinsic<Intrinsic::stepvector>()))
    return {ConstantInt::get(Ty, 0), ConstantInt::get(Ty, 1)};

  auto *I = cast<Instruction>(V);
  if (auto *Phi = dyn_cast<PHINode>(I)) {
    BinaryOperator *Next;
    Value *Start, *Step;
    [[maybe_unused]] bool Matches =
        matchSimpleRecurrence(Phi, Next, Start, Step);
    assert(Matches && "not a series");
    Series First = getSeries(Start);
    unsigned Entry = Phi->getIncomingValue(0) == Next ? 1 : 0;
    auto *Scalar = PHINode::Create(Ty, 2, Phi->getName() + ".first",
                                   Phi->getIterator());
    auto *NextScalar = BinaryOperator::CreateAdd(
        Scalar, getSplatValue(Step), "", Next->getIterator());
    Scalar->addIncoming(First.Start, Phi->getIncomingBlock(Entry));
    Scalar->addIncoming(NextScalar, Phi->getIncomingBlock(1 - Entry));
    return {Scalar, First.Stride};
  }

  if (auto *GEP = dyn_cast<GetElementPtrInst>(I)) {
    Value *Base = GEP->getPointerOperand();
    Series S = {Base, ConstantInt::get(StrideTy, 0)};
    if (Base->getType()->isVectorTy())
      S = getSeries(Base);
    SmallVector<std::pair<Series, uint64_t>> Indices;
    for (gep_type_iterator It = gep_type_begin(GEP), End = gep_type_end(GEP);
         It != End; ++It) {
      Value *Index = It.getOperand();
      if (!Index->getType()->isVectorTy())
        Indices.push_back({{Index, nullptr}, 0});
      else if (Value *Element = getSplatValue(Index))
        Indices.push_back({{Element, nullptr}, 0});
      else
        Indices.push_back({getSeries(Index),
                           It.getSequentialElementStride(*DL).getFixedValue()});
    }
    BuilderTy Builder(GEP->getContext(), InstSimplifyFolder(*DL));
    Builder.SetInsertPoint(GEP);
    SmallVector<Value *> Starts;
    for (auto &[Index, Size] : Indices) {
      Starts.push_back(Index.Start);
      if (Index.Stride)
        S.Stride = Builder.CreateAdd(
            S.Stride, Builder.CreateMul(Index.Stride,
                                        ConstantInt::get(StrideTy, Size)));
    }
    S.Start = Builder.CreateGEP(GEP->getSourceElementType(), S.Start, Starts);
    return S;
  }

  Series A = getSeries(I->getOperand(0)), B = getSeries(I->getOperand(1));
  BuilderTy Builder(I->getContext(), InstSimplifyFolder(*DL));
  Builder.SetInsertPoint(I);
  switch (I->getOpcode()) {
  case Instruction::Or:
  case Instruction::Add:
    return {Builder.CreateAdd(A.Start, B.Start),
            Builder.CreateAdd(A.Stride, B.Stride)};
  case Instruction::Sub:
    return {Builder.CreateSub(A.Start, B.Start),
            Builder.CreateSub(A.Stride, B.Stride)};
  case Instruction::Xor:
    return {Builder.CreateNot(A.Start), Builder.CreateNeg(A.Stride)};
  case Instruction::Mul:
    if (getSplatValue(I->getOperand(0)))
      std::swap(A, B);
    return {Builder.CreateMul(A.Start, B.Start),
            Builder.CreateMul(A.Stride, B.Start)};
  case Instruction::Shl:
    return {Builder.CreateShl(A.Start, B.Start),
            Builder.CreateShl(A.Stride, B.Start)};
  default:
    llvm_unreachable("not a series");
  }
}

//===----------------------------------------------------------------------===//
// Accesses.
//===----------------------------------------------------------------------===//

Value *BedrockGatherScatter::useStride(const Access &A, BuilderTy &Builder) {
  if (!isSeries(A.Addresses))
    return nullptr;
  Series S = getSeries(A.Addresses);
  if (!A.Stored)
    return Builder.CreateIntrinsic(
        Intrinsic::bedrock_gather_stride, {A.Ty},
        {S.Start, S.Stride, A.Mask, A.II->getArgOperand(2)});
  auto *Stride = dyn_cast<ConstantInt>(S.Stride);
  if (!Stride || Stride->getValue().abs().ult(
                     DL->getTypeStoreSize(A.Ty->getElementType())))
    return nullptr;
  return Builder.CreateIntrinsic(Intrinsic::bedrock_scatter_stride, {A.Ty},
                                 {A.Stored, S.Start, S.Stride, A.Mask});
}

Value *BedrockGatherScatter::useIndices(const Access &A, BuilderTy &Builder) {
  if (A.Stored)
    return nullptr;
  unsigned Bits = DL->getTypeSizeInBits(A.Ty->getElementType());
  uint64_t Bytes = Bits / 8;
  auto *IndexTy = VectorType::get(Builder.getIntNTy(Bits),
                                  A.Ty->getElementCount());
  Value *Base = nullptr, *Index = nullptr;
  uint64_t Size = 1;
  // One index of the addresses is not the same for all elements.
  SmallVector<std::pair<Type *, SmallVector<Value *>>> Steps;
  Value *Rest = A.Addresses;
  while (auto *GEP = dyn_cast<GetElementPtrInst>(Rest)) {
    SmallVector<Value *> Indices;
    for (gep_type_iterator It = gep_type_begin(GEP), End = gep_type_end(GEP);
         It != End; ++It) {
      Value *V = It.getOperand();
      if (V->getType()->isVectorTy())
        V = getSplatValue(V);
      if (!V) {
        TypeSize Step = It.getSequentialElementStride(*DL);
        if (Index || Step.isScalable())
          break;
        Index = It.getOperand();
        Size = Step.getFixedValue();
        V = Constant::getNullValue(Index->getType()->getScalarType());
      }
      Indices.push_back(V);
    }
    if (Indices.size() != GEP->getNumIndices())
      break;
    Steps.push_back({GEP->getSourceElementType(), Indices});
    Rest = GEP->getPointerOperand();
  }
  Base = Rest->getType()->isVectorTy() ? getSplatValue(Rest) : Rest;
  if (Base && Index)
    for (auto &[Ty, Indices] : reverse(Steps))
      Base = Builder.CreateGEP(Ty, Base, Indices);
  // The addresses themselves are indices of 64 bits.
  if (!Base || !Index) {
    if (Bits != 64)
      return nullptr;
    Base = ConstantPointerNull::get(
        cast<PointerType>(A.Addresses->getType()->getScalarType()));
    Index = Builder.CreatePtrToInt(A.Addresses, IndexTy);
    Size = 1;
  }

  // A number that all indices have goes to the base.
  Value *Added;
  while (match(Index, m_Add(m_Value(Rest), m_Value(Added))) &&
         Index->getType()->getScalarSizeInBits() == 64) {
    if (getSplatValue(Rest))
      std::swap(Rest, Added);
    Value *Offset = getSplatValue(Added);
    if (!Offset)
      break;
    Base = Builder.CreatePtrAdd(
        Base, Builder.CreateMul(Offset, Builder.getInt64(Size)));
    Index = Rest;
  }

  bool IsScaled = Size == Bytes;
  if (Bits == 64) {
    Index = Builder.CreateSExt(Index, IndexTy);
    if (!IsScaled)
      Index = Builder.CreateMul(Index, ConstantInt::get(IndexTy, Size));
  } else {
    SimplifyQuery Q(*DL, A.II);
    KnownBits Bounds = computeKnownBits(Index, Q);
    unsigned Unsigned = Bounds.countMaxActiveBits();
    unsigned Signed = ComputeMaxSignificantBits(Index, *DL, nullptr, A.II);
    unsigned Shift = IsScaled ? 0 : Log2_64_Ceil(Size);
    // An index is unsigned where it is scaled, and signed where it is not.
    bool FitsUnsigned = IsScaled && Bounds.isNonNegative() && Unsigned <= Bits;
    if (!FitsUnsigned && Signed + Shift > Bits)
      return nullptr;
    Index = Builder.CreateSExtOrTrunc(Index, IndexTy);
    if (!IsScaled) {
      Index = Builder.CreateMul(Index, ConstantInt::get(IndexTy, Size));
    } else if (!FitsUnsigned) {
      // The least signed index becomes 0.
      APInt Least = APInt::getSignMask(Bits);
      Index = Builder.CreateXor(Index, ConstantInt::get(IndexTy, Least));
      Base = Builder.CreatePtrAdd(
          Base, Builder.getInt64(-int64_t(Least.getZExtValue() * Bytes)));
    }
  }
  return Builder.CreateIntrinsic(
      Intrinsic::bedrock_gather_index, {A.Ty},
      {Base, Index, Builder.getInt1(IsScaled), A.Mask, A.II->getArgOperand(2)});
}

/// One access for each element, in order.
void BedrockGatherScatter::useLoop(const Access &A) {
  Type *Element = A.Ty->getElementType();
  IRBuilder<> Builder(A.II);
  AllocaInst *Result = nullptr;
  if (!A.Stored) {
    Builder.SetInsertPointPastAllocas(A.II->getFunction());
    Result = Builder.CreateAlloca(A.Ty);
    Builder.SetInsertPoint(A.II);
    Builder.CreateStore(A.II->getArgOperand(2), Result);
  }
  SplitBlockAndInsertForEachLane(
      A.Ty->getElementCount(), Type::getInt64Ty(A.II->getContext()),
      A.II->getIterator(), [&](IRBuilderBase &Loop, Value *Lane) {
        Value *IsActive = Loop.CreateExtractElement(A.Mask, Lane);
        Instruction *Then = SplitBlockAndInsertIfThen(
            IsActive, Loop.GetInsertPoint(), /*Unreachable=*/false);
        IRBuilder<> One(Then);
        Value *Address = One.CreateExtractElement(A.Addresses, Lane);
        if (A.Stored) {
          One.CreateAlignedStore(One.CreateExtractElement(A.Stored, Lane),
                                 Address, A.Alignment);
          return;
        }
        Value *Loaded = One.CreateAlignedLoad(Element, Address, A.Alignment);
        One.CreateStore(Loaded, One.CreateGEP(Element, Result, Lane));
      });
  if (Result) {
    Builder.SetInsertPoint(A.II);
    A.II->replaceAllUsesWith(Builder.CreateLoad(A.Ty, Result));
  }
}

bool BedrockGatherScatter::runOnFunction(Function &F) {
  DL = &F.getDataLayout();
  SmallVector<IntrinsicInst *> Accesses;
  SmallVector<ExtractElementInst *> Firsts;
  for (BasicBlock &BB : F)
    for (Instruction &I : BB) {
      if (auto *First = dyn_cast<ExtractElementInst>(&I);
          First && First->getType()->isIntOrPtrTy() &&
          isa<ScalableVectorType>(First->getVectorOperandType()) &&
          match(First->getIndexOperand(), m_Zero()))
        Firsts.push_back(First);
      if (auto *II = dyn_cast<IntrinsicInst>(&I))
        if (II->getIntrinsicID() == Intrinsic::masked_gather ||
            II->getIntrinsicID() == Intrinsic::masked_scatter)
          if (Access A(II); isa<ScalableVectorType>(A.Ty))
            Accesses.push_back(II);
    }

  bool Changed = !Accesses.empty();
  SmallVector<WeakTrackingVH> Dead;
  for (ExtractElementInst *First : Firsts) {
    Value *V = First->getVectorOperand();
    if (!isSeries(V))
      continue;
    Dead.push_back(V);
    First->replaceAllUsesWith(getSeries(V).Start);
    First->eraseFromParent();
    Changed = true;
  }
  for (IntrinsicInst *II : Accesses) {
    Access A(II);
    Dead.push_back(A.Addresses);
    BuilderTy Builder(II->getContext(), InstSimplifyFolder(*DL));
    Builder.SetInsertPoint(II);
    Value *New = useStride(A, Builder);
    if (!New)
      New = useIndices(A, Builder);
    if (New) {
      cast<Instruction>(New)->setAAMetadata(II->getAAMetadata());
      if (!A.Stored) {
        New->takeName(II);
        II->replaceAllUsesWith(New);
      }
    } else {
      useLoop(A);
    }
    II->eraseFromParent();
  }
  Known.clear();
  // A counter that only the addresses used goes with them.
  for (WeakTrackingVH &V : Dead)
    if (auto *I = dyn_cast_or_null<Instruction>(V))
      RecursivelyDeleteTriviallyDeadInstructions(I);
  for (BasicBlock &BB : F)
    if (Changed)
      DeleteDeadPHIs(&BB);
  return Changed;
}
