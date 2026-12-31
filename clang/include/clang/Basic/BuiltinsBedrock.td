//===--- BuiltinsBedrock.td - Bedrock builtin database --------*- C++ -*-===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//

include "clang/Basic/BuiltinsBase.td"

// Integers are 64 bits wide here, as the registers are. The headers give the
// functions their types.
class BedrockBuiltin<string prototype, string features = ""> : TargetBuiltin {
  let Spellings = ["__builtin_bedrock_" # NAME];
  let Prototype = prototype;
  let Features = features;
}

let Attributes = [NoThrow, Const] in {
def cpuid : BedrockBuiltin<"uint64_t(uint64_t)">;
def clmul_u8 : BedrockBuiltin<"uint64_t(uint64_t, uint64_t)">;
def clmul_u16 : BedrockBuiltin<"uint64_t(uint64_t, uint64_t)">;
def clmul_u32 : BedrockBuiltin<"uint64_t(uint64_t, uint64_t)">;
def clmul_u64 : BedrockBuiltin<"uint64_t(uint64_t, uint64_t)">;
def clmulh_u64 : BedrockBuiltin<"uint64_t(uint64_t, uint64_t)">;
def crc32_u8 : BedrockBuiltin<"uint64_t(uint64_t, uint64_t)">;
def crc32_u16 : BedrockBuiltin<"uint64_t(uint64_t, uint64_t)">;
def crc32_u32 : BedrockBuiltin<"uint64_t(uint64_t, uint64_t)">;
def crc32_u64 : BedrockBuiltin<"uint64_t(uint64_t, uint64_t)">;
def crc32c_u8 : BedrockBuiltin<"uint64_t(uint64_t, uint64_t)">;
def crc32c_u16 : BedrockBuiltin<"uint64_t(uint64_t, uint64_t)">;
def crc32c_u32 : BedrockBuiltin<"uint64_t(uint64_t, uint64_t)">;
def crc32c_u64 : BedrockBuiltin<"uint64_t(uint64_t, uint64_t)">;
def fclass_f32 : BedrockBuiltin<"uint64_t(float)">;
def fclass_f64 : BedrockBuiltin<"uint64_t(double)">;
}

let Attributes = [NoThrow] in {
def rdpmc : BedrockBuiltin<"uint64_t(_Constant unsigned int)">;
def read_time : BedrockBuiltin<"uint64_t()">;
def read_status : BedrockBuiltin<"uint64_t()">;
def breakpoint : BedrockBuiltin<"void()">;
def trace : BedrockBuiltin<"void(_Constant unsigned int)">;
def relax : BedrockBuiltin<"void()">;
def yield : BedrockBuiltin<"void()">;
def speculation_fence : BedrockBuiltin<"void()">;

def read_fence : BedrockBuiltin<"void()">;
def write_fence : BedrockBuiltin<"void()">;
def address_fence : BedrockBuiltin<"void()">;
def wait_u8 : BedrockBuiltin<"void(void const volatile *, uint64_t)", "wait">;
def wait_u16 : BedrockBuiltin<"void(void const volatile *, uint64_t)", "wait">;
def wait_u32 : BedrockBuiltin<"void(void const volatile *, uint64_t)", "wait">;
def wait_u64 : BedrockBuiltin<"void(void const volatile *, uint64_t)", "wait">;
def wake : BedrockBuiltin<"void(void const volatile *)", "wait">;

def read_fstatus : BedrockBuiltin<"uint64_t()">;
def write_fstatus : BedrockBuiltin<"void(uint64_t)">;
def read_fflags : BedrockBuiltin<"uint64_t()">;
def write_fflags : BedrockBuiltin<"void(uint64_t)">;

foreach Name = ["facosa", "fasina", "fatana", "fatanha", "fcosa", "fcosha",
                "fetoxa", "fetoxm1a", "flog10a", "flog2a", "flogna", "flognp1a",
                "fsina", "fsinha", "ftana", "ftanha", "ftentoxa", "ftwotoxa"] in {
  def Name#_f32 : BedrockBuiltin<"float(float)", "fptransa">;
  def Name#_f64 : BedrockBuiltin<"double(double)", "fptransa">;
}
def fsincosa_f32 : BedrockBuiltin<"void(float, float *, float *)", "fptransa">;
def fsincosa_f64
    : BedrockBuiltin<"void(double, double *, double *)", "fptransa">;

// One cache-maintenance block.
def flush_dcache_block : BedrockBuiltin<"void(void *)">;
def invalidate_dcache_block : BedrockBuiltin<"void(void *)">;
def invalidate_icache_block : BedrockBuiltin<"void(void *)">;
def writeback_dcache_block : BedrockBuiltin<"void(void *)">;
def sync_cache_block : BedrockBuiltin<"void(void *)">;

def invalidate_tlb : BedrockBuiltin<"void()">;
def invalidate_page : BedrockBuiltin<"void(uint64_t)">;
def invalidate_asid : BedrockBuiltin<"void(_Constant unsigned int)">;
def switch_page_table : BedrockBuiltin<"void(uint64_t)">;
def switch_page_table_asid : BedrockBuiltin<"void(uint64_t, uint64_t)">;
// The result tells if the query has a value.
def virtual_to_physical : BedrockBuiltin<"bool(uint64_t, uint64_t *)">;
def page_table_query
    : BedrockBuiltin<"bool(_Constant unsigned int, uint64_t, uint64_t *)">;

def write_status : BedrockBuiltin<"void(uint64_t)">;
def read_control_register :
    BedrockBuiltin<"uint64_t(_Constant unsigned int)">;
def write_control_register :
    BedrockBuiltin<"void(_Constant unsigned int, uint64_t)">;
def read_segment_register :
    BedrockBuiltin<"uint64_t(_Constant unsigned int)">;
def read_code_segment : BedrockBuiltin<"uint64_t()">;
def write_segment_register :
    BedrockBuiltin<"void(_Constant unsigned int, uint64_t)">;

def timer_arm : BedrockBuiltin<"void(uint64_t, uint64_t)">;
def timer_cancel : BedrockBuiltin<"void()">;
def halt : BedrockBuiltin<"void()">;
def reset : BedrockBuiltin<"void()">;
}
