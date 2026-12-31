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
