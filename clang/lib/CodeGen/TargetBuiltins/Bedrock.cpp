//===--- Bedrock.cpp - Emit LLVM code for Bedrock builtins ---------------===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//

#include "CodeGenFunction.h"
#include "CodeGenModule.h"
#include "clang/Basic/TargetBuiltins.h"
#include "llvm/IR/IntrinsicsBedrock.h"

using namespace clang;
using namespace CodeGen;
using namespace llvm;

namespace {

/// How bedrock_vector.td lowers a vector builtin.
enum class Lowering {
  CallIntrinsic,
  CallCompare,
  Splat,
  Zero,
  ElementNumbers,
  Bitcast,
  LoadOthers,
  LoadZero,
  Store,
  LoadTuple,
  StoreTuple,
  CreateTuple,
  GetVector,
  GatherStride,
  GatherAddress,
  GatherOffset,
  GatherIndex,
  ScatterStride,
  ScatterAddress,
  ScatterOffset,
  ScatterIndex,
  And,
  Or,
  Xor,
  Not,
  Select,
  LoadPredicate,
  StorePredicate,
  TestAny,
  TestNone,
  TestAll,
  Loop,
  ElementCount,
  AddElementCount,
};

/// Emits the vector functions of <bedrockvectorintrin.h>.
class VectorFunctionEmitter {
  CodeGenFunction &CGF;
  CGBuilderTy &Builder;
  const CallExpr *E;
  /// The type of the result.
  llvm::Type *Ty;
  SmallVector<Value *, 6> Args;

public:
  VectorFunctionEmitter(CodeGenFunction &CGF, const CallExpr *E)
      : CGF(CGF), Builder(CGF.Builder), E(E), Ty(CGF.ConvertType(E->getType())) {
  }

  Value *emit(Intrinsic::ID ID, Lowering How, unsigned ElementBits,
              unsigned Operand);

private:
  const Align ByteAlign = Align(1);

  static ScalableVectorType *getVectorType(llvm::Type *T) {
    return cast<ScalableVectorType>(T);
  }

  /// The type that memory instructions have for a vector. The back end has halves
  /// only as the bits of integers.
  llvm::Type *getMemoryType(llvm::Type *T) {
    return T->getScalarType()->isHalfTy()
               ? llvm::VectorType::getInteger(getVectorType(T))
               : T;
  }
  Value *toMemory(Value *V) {
    return Builder.CreateBitCast(V, getMemoryType(V->getType()));
  }

  /// A predicate for the elements of a vector of the type T.
  Value *getMask(Value *Predicate, llvm::Type *T) {
    ElementCount Count = getVectorType(T)->getElementCount();
    return getMask(Predicate, Count);
  }
  Value *getMask(Value *Predicate, ElementCount Count) {
    llvm::Type *MaskTy = llvm::VectorType::get(Builder.getInt1Ty(), Count);
    if (Predicate->getType() == MaskTy)
      return Predicate;
    return Builder.CreateIntrinsic(
        MaskTy, Intrinsic::bedrock_predicate_from_bytes, {Predicate});
  }

  /// An element as an intrinsic has it in a register.
  llvm::Type *getRegisterType(llvm::Type *T) {
    if (T->isHalfTy())
      return Builder.getFloatTy();
    return T->isIntegerTy() ? Builder.getInt64Ty() : T;
  }
  Value *toRegister(Value *V) {
    llvm::Type *T = V->getType();
    if (T->isHalfTy())
      return Builder.CreateBitCast(
          Builder.CreateZExt(Builder.CreateBitCast(V, Builder.getInt16Ty()),
                             Builder.getInt32Ty()),
          Builder.getFloatTy());
    return T->isIntegerTy() ? Builder.CreateZExt(V, Builder.getInt64Ty()) : V;
  }
  Value *fromRegister(Value *V) {
    if (Ty->isHalfTy())
      return Builder.CreateBitCast(
          Builder.CreateTrunc(Builder.CreateBitCast(V, Builder.getInt32Ty()),
                              Builder.getInt16Ty()),
          Ty);
    return Ty->isIntegerTy() ? Builder.CreateTrunc(V, Ty) : V;
  }

  Value *emitGather(Intrinsic::ID ID, ArrayRef<Value *> Address) {
    SmallVector<Value *, 5> Ops(Address);
    Ops.push_back(getMask(Args[0], Ty));
    Ops.push_back(toMemory(Args[1]));
    return Builder.CreateBitCast(
        Builder.CreateIntrinsic(getMemoryType(Ty), ID, Ops), Ty);
  }
  Value *emitScatter(Intrinsic::ID ID, ArrayRef<Value *> Address) {
    SmallVector<Value *, 5> Ops{toMemory(Args[1])};
    llvm::append_range(Ops, Address);
    Ops.push_back(getMask(Args[0], Args[1]->getType()));
    return Builder.CreateIntrinsic(Builder.getVoidTy(), ID, Ops);
  }
  Value *emitTestAny() {
    return Builder.CreateOrReduce(Builder.CreateAnd(Args[0], Args[1]));
  }
  Value *emitLoop(unsigned ElementBits);
};

} // namespace

Value *VectorFunctionEmitter::emitLoop(unsigned ElementBits) {
  Address Objects[] = {CGF.EmitPointerWithAlignment(E->getArg(0)),
                       CGF.EmitPointerWithAlignment(E->getArg(1)),
                       CGF.EmitPointerWithAlignment(E->getArg(2))};
  Value *Remaining = Builder.CreateLoad(Objects[0]);
  Value *Offset = Builder.CreateLoad(Objects[1]);
  Value *Predicate = Builder.CreateLoad(Objects[2]);
  Value *Mask =
      getMask(Predicate, ElementCount::getScalable(128 / ElementBits));
  auto *Results =
      llvm::StructType::get(Builder.getInt64Ty(), Builder.getInt64Ty(), Mask->getType());
  Value *Next = Builder.CreateIntrinsic(Results, Intrinsic::bedrock_ploop,
                                        {Remaining, Offset, Mask});
  Builder.CreateStore(Builder.CreateExtractValue(Next, 0), Objects[0]);
  Builder.CreateStore(Builder.CreateExtractValue(Next, 1), Objects[1]);
  Value *NextPredicate = Builder.CreateExtractValue(Next, 2);
  if (NextPredicate->getType() != Predicate->getType())
    NextPredicate = Builder.CreateIntrinsic(
        Predicate->getType(), Intrinsic::bedrock_predicate_to_bytes,
        {NextPredicate});
  Builder.CreateStore(NextPredicate, Objects[2]);
  return Builder.CreateZExt(Builder.CreateIsNotNull(Remaining), Ty);
}

Value *VectorFunctionEmitter::emit(Intrinsic::ID ID, Lowering How,
                                   unsigned ElementBits, unsigned Operand) {
  // A loop needs the alignment of its objects.
  if (How == Lowering::Loop)
    return emitLoop(ElementBits);
  for (const Expr *Arg : E->arguments())
    Args.push_back(CGF.EmitScalarExpr(Arg));

  switch (How) {
  case Lowering::CallIntrinsic: {
    SmallVector<Value *, 6> Ops;
    for (Value *Arg : Args)
      Ops.push_back(toRegister(Arg));
    return fromRegister(Builder.CreateIntrinsic(getRegisterType(Ty), ID, Ops));
  }
  case Lowering::CallCompare:
    return Builder.CreateIntrinsic(
        Ty, ID, {Args[0], Args[1], Args[2], Builder.getInt32(Operand)});

  case Lowering::Splat:
    if (Args[0]->getType()->isHalfTy())
      return Builder.CreateIntrinsic(Ty, Intrinsic::bedrock_vfdup_half,
                                     {toRegister(Args[0])});
    return Builder.CreateVectorSplat(getVectorType(Ty)->getElementCount(),
                                     Args[0]);
  case Lowering::Zero:
    return Constant::getNullValue(Ty);
  case Lowering::ElementNumbers:
    return Builder.CreateStepVector(Ty);
  case Lowering::Bitcast:
    return Builder.CreateBitCast(Args[0], Ty);

  case Lowering::LoadOthers:
    return Builder.CreateBitCast(
        Builder.CreateMaskedLoad(getMemoryType(Ty), Args[2], ByteAlign,
                                 getMask(Args[0], Ty), toMemory(Args[1])),
        Ty);
  case Lowering::LoadZero:
    return Builder.CreateBitCast(
        Builder.CreateMaskedLoad(getMemoryType(Ty), Args[1], ByteAlign,
                                 getMask(Args[0], Ty),
                                 Constant::getNullValue(getMemoryType(Ty))),
        Ty);
  case Lowering::Store:
    return Builder.CreateMaskedStore(toMemory(Args[1]), Args[2], ByteAlign,
                                     getMask(Args[0], Args[1]->getType()));

  case Lowering::LoadTuple: {
    static constexpr Intrinsic::ID IDs[] = {
        Intrinsic::bedrock_load_structures2, Intrinsic::bedrock_load_structures3,
        Intrinsic::bedrock_load_structures4};
    unsigned Count = Ty->getStructNumElements();
    llvm::Type *VT = Ty->getStructElementType(0);
    SmallVector<llvm::Type *, 4> Types(Count, getMemoryType(VT));
    Value *Loaded =
        Builder.CreateIntrinsic(llvm::StructType::get(CGF.getLLVMContext(), Types),
                                IDs[Count - 2], {Args[1], getMask(Args[0], VT)});
    Value *Tuple = PoisonValue::get(Ty);
    for (unsigned I = 0; I != Count; ++I)
      Tuple = Builder.CreateInsertValue(
          Tuple, Builder.CreateBitCast(Builder.CreateExtractValue(Loaded, I), VT),
          I);
    return Tuple;
  }
  case Lowering::StoreTuple: {
    static constexpr Intrinsic::ID IDs[] = {
        Intrinsic::bedrock_store_structures2,
        Intrinsic::bedrock_store_structures3,
        Intrinsic::bedrock_store_structures4};
    unsigned Count = Args[1]->getType()->getStructNumElements();
    SmallVector<Value *, 6> Ops;
    for (unsigned I = 0; I != Count; ++I)
      Ops.push_back(toMemory(Builder.CreateExtractValue(Args[1], I)));
    Ops.push_back(Args[2]);
    Ops.push_back(
        getMask(Args[0], Args[1]->getType()->getStructElementType(0)));
    return Builder.CreateIntrinsic(Builder.getVoidTy(), IDs[Count - 2], Ops);
  }
  case Lowering::CreateTuple: {
    Value *Tuple = PoisonValue::get(Ty);
    for (auto [I, Arg] : enumerate(Args))
      Tuple = Builder.CreateInsertValue(Tuple, Arg, I);
    return Tuple;
  }
  case Lowering::GetVector:
    return Builder.CreateExtractValue(
        Args[0], cast<ConstantInt>(Args[1])->getZExtValue());

  case Lowering::GatherStride:
    return emitGather(Intrinsic::bedrock_gather_stride, {Args[2], Args[3]});
  case Lowering::GatherAddress:
    return emitGather(Intrinsic::bedrock_gather_address, {Args[2]});
  case Lowering::GatherOffset:
    return emitGather(Intrinsic::bedrock_gather_index,
                      {Args[2], Args[3], Builder.getFalse()});
  case Lowering::GatherIndex:
    return emitGather(Intrinsic::bedrock_gather_index,
                      {Args[2], Args[3], Builder.getTrue()});
  case Lowering::ScatterStride:
    return emitScatter(Intrinsic::bedrock_scatter_stride, {Args[2], Args[3]});
  case Lowering::ScatterAddress:
    return emitScatter(Intrinsic::bedrock_scatter_address, {Args[2]});
  case Lowering::ScatterOffset:
    return emitScatter(Intrinsic::bedrock_scatter_index,
                       {Args[2], Args[3], Builder.getFalse()});
  case Lowering::ScatterIndex:
    return emitScatter(Intrinsic::bedrock_scatter_index,
                       {Args[2], Args[3], Builder.getTrue()});

  case Lowering::And:
    return Builder.CreateAnd(Args[0], Args[1]);
  case Lowering::Or:
    return Builder.CreateOr(Args[0], Args[1]);
  case Lowering::Xor:
    return Builder.CreateXor(Args[0], Args[1]);
  case Lowering::Not:
    return Builder.CreateNot(Args[0]);
  case Lowering::Select:
    // The control, the old destination and the source.
    return Builder.CreateSelect(Args[0], Args[2], Args[1]);
  case Lowering::LoadPredicate:
    return Builder.CreateAlignedLoad(Ty, Args[0], ByteAlign);
  case Lowering::StorePredicate:
    return Builder.CreateAlignedStore(Args[0], Args[1], ByteAlign);

  case Lowering::TestAny:
    return Builder.CreateZExt(emitTestAny(), Ty);
  case Lowering::TestNone:
    return Builder.CreateZExt(Builder.CreateNot(emitTestAny()), Ty);
  case Lowering::TestAll:
    return Builder.CreateZExt(
        Builder.CreateAndReduce(
            Builder.CreateOr(Builder.CreateNot(Args[0]), Args[1])),
        Ty);

  case Lowering::Loop:
    break;
  case Lowering::ElementCount:
    return Builder.CreateElementCount(
        Ty, ElementCount::getScalable(128 / ElementBits));
  case Lowering::AddElementCount: {
    int64_t Multiple = cast<ConstantInt>(Args[1])->getSExtValue();
    Value *Elements = Builder.CreateElementCount(
        Ty, ElementCount::getScalable(128 / ElementBits));
    return Builder.CreateAdd(
        Args[0], Builder.CreateMul(Elements, Builder.getInt64(Multiple)));
  }
  }
  llvm_unreachable("unknown lowering");
}

// Every other builtin is a ClangBuiltin in IntrinsicsBedrock.td.
Value *CodeGenFunction::EmitBedrockBuiltinExpr(unsigned BuiltinID,
                                               const CallExpr *E) {
  auto EmitCall = [&](Intrinsic::ID ID, ArrayRef<Value *> Args) {
    return Builder.CreateCall(CGM.getIntrinsic(ID), Args);
  };
  auto Store = [&](Value *Results, unsigned Index, const Expr *Pointer) {
    Address Destination = EmitPointerWithAlignment(Pointer);
    Builder.CreateStore(Builder.CreateExtractValue(Results, Index),
                        Destination);
  };
  switch (BuiltinID) {
#define BEDROCK_VECTOR_BUILTIN(ID, INTRINSIC, LOWERING, ELEMENT_BITS, OPERAND) \
  case Bedrock::ID:                                                            \
    return VectorFunctionEmitter(*this, E)                                     \
        .emit(Intrinsic::INTRINSIC, Lowering::LOWERING, ELEMENT_BITS, OPERAND);
#include "clang/Basic/bedrock_vector_builtins.inc"
  case Bedrock::BI__builtin_bedrock_fsincosa_f32:
  case Bedrock::BI__builtin_bedrock_fsincosa_f64: {
    Intrinsic::ID ID = BuiltinID == Bedrock::BI__builtin_bedrock_fsincosa_f32
                           ? Intrinsic::bedrock_fsincosa_f32
                           : Intrinsic::bedrock_fsincosa_f64;
    Value *Results = EmitCall(ID, {EmitScalarExpr(E->getArg(0))});
    Store(Results, 0, E->getArg(1));
    Store(Results, 1, E->getArg(2));
    return Results;
  }
  case Bedrock::BI__builtin_bedrock_virtual_to_physical: {
    Value *Results = EmitCall(Intrinsic::bedrock_virtual_to_physical,
                              {EmitScalarExpr(E->getArg(0))});
    Store(Results, 0, E->getArg(1));
    return Builder.CreateIsNotNull(Builder.CreateExtractValue(Results, 1));
  }
  case Bedrock::BI__builtin_bedrock_page_table_query: {
    Value *Level = EmitScalarExpr(E->getArg(0));
    Value *Linear = EmitScalarExpr(E->getArg(1));
    Value *Results =
        EmitCall(Intrinsic::bedrock_page_table_query, {Level, Linear});
    Store(Results, 0, E->getArg(2));
    return Builder.CreateIsNotNull(Builder.CreateExtractValue(Results, 1));
  }
  }
  return nullptr;
}
