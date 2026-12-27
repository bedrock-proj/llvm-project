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

Value *CodeGenFunction::EmitBedrockBuiltinExpr(unsigned BuiltinID,
                                               const CallExpr *E) {
  auto EmitI64 = [&](unsigned Arg) {
    Value *V = EmitScalarExpr(E->getArg(Arg));
    return Builder.CreateZExtOrTrunc(V, Builder.getInt64Ty());
  };
  auto EmitCall = [&](Intrinsic::ID ID, ArrayRef<Value *> Args = {}) {
    return Builder.CreateCall(CGM.getIntrinsic(ID), Args);
  };
  auto TruncateResult = [&](Value *V) {
    llvm::Type *ResultTy = ConvertType(E->getType());
    return ResultTy == V->getType() ? V
                                    : Builder.CreateZExtOrTrunc(V, ResultTy);
  };
  switch (BuiltinID) {
  case Bedrock::BI__builtin_bedrock_read_status:
    return TruncateResult(EmitCall(Intrinsic::bedrock_read_status));

  case Bedrock::BI__builtin_bedrock_clmul_u8:
  case Bedrock::BI__builtin_bedrock_clmul_u16:
  case Bedrock::BI__builtin_bedrock_clmul_u32:
  case Bedrock::BI__builtin_bedrock_clmul_u64: {
    Intrinsic::ID ID = Intrinsic::bedrock_clmul_u8;
    if (BuiltinID == Bedrock::BI__builtin_bedrock_clmul_u16)
      ID = Intrinsic::bedrock_clmul_u16;
    else if (BuiltinID == Bedrock::BI__builtin_bedrock_clmul_u32)
      ID = Intrinsic::bedrock_clmul_u32;
    else if (BuiltinID == Bedrock::BI__builtin_bedrock_clmul_u64)
      ID = Intrinsic::bedrock_clmul_u64;
    return TruncateResult(EmitCall(ID, {EmitI64(0), EmitI64(1)}));
  }

  case Bedrock::BI__builtin_bedrock_write_status:
    return EmitCall(Intrinsic::bedrock_write_status, {EmitI64(0)});
  case Bedrock::BI__builtin_bedrock_read_control_register:
    return EmitCall(Intrinsic::bedrock_read_control_register,
                    {EmitScalarExpr(E->getArg(0))});
  case Bedrock::BI__builtin_bedrock_write_control_register:
    return EmitCall(Intrinsic::bedrock_write_control_register,
                    {EmitScalarExpr(E->getArg(0)), EmitI64(1)});
  case Bedrock::BI__builtin_bedrock_read_segment_register:
    return EmitCall(Intrinsic::bedrock_read_segment_register,
                    {EmitScalarExpr(E->getArg(0))});
  case Bedrock::BI__builtin_bedrock_read_code_segment:
    return EmitCall(Intrinsic::bedrock_read_code_segment);
  case Bedrock::BI__builtin_bedrock_write_segment_register:
    return EmitCall(Intrinsic::bedrock_write_segment_register,
                    {EmitScalarExpr(E->getArg(0)), EmitI64(1)});
  }
  return nullptr;
}
