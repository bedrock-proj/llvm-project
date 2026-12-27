//===--- BuiltinsBedrock.td - Bedrock builtin database --------*- C++ -*-===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//

include "clang/Basic/BuiltinsBase.td"

class BedrockBuiltin<string prototype> : TargetBuiltin {
  let Spellings = ["__builtin_bedrock_" # NAME];
  let Prototype = prototype;
}

let Attributes = [NoThrow] in {
def read_status : BedrockBuiltin<"unsigned short()">;
}

let Attributes = [NoThrow, Const] in {
def clmul_u8 : BedrockBuiltin<"unsigned char(unsigned char, unsigned char)">;
def clmul_u16 : BedrockBuiltin<"unsigned short(unsigned short, unsigned short)">;
def clmul_u32 : BedrockBuiltin<"unsigned int(unsigned int, unsigned int)">;
def clmul_u64 : BedrockBuiltin<"uint64_t(uint64_t, uint64_t)">;
}

let Attributes = [NoThrow] in {
def write_status : BedrockBuiltin<"void(unsigned short)">;
def read_control_register :
    BedrockBuiltin<"uint64_t(_Constant unsigned int)">;
def write_control_register :
    BedrockBuiltin<"void(_Constant unsigned int, uint64_t)">;
def read_segment_register :
    BedrockBuiltin<"uint64_t(_Constant unsigned int)">;
def read_code_segment : BedrockBuiltin<"uint64_t()">;
def write_segment_register :
    BedrockBuiltin<"void(_Constant unsigned int, uint64_t)">;
}
