// REQUIRES: bedrock-registered-target
// RUN: %clang_cc1 -triple bedrock -std=c11 -ffreestanding -O1 -internal-isystem %S/../../lib/Headers -emit-llvm -o - %s | FileCheck %s

#include <bedrockintrin.h>

// CHECK-LABEL: define{{.*}} i64 @integer
// CHECK: call i64 @llvm.bedrock.clmul.u8
// CHECK: call i64 @llvm.bedrock.clmul.u16
// CHECK: call i64 @llvm.bedrock.clmul.u32
// CHECK: call i64 @llvm.bedrock.clmul.u64
uint64_t integer(uint64_t a, uint64_t b) {
  return __bedrock_clmul_u8(a, b) + __bedrock_clmul_u16(a, b) +
         __bedrock_clmul_u32(a, b) + __bedrock_clmul_u64(a, b);
}

// CHECK-LABEL: define{{.*}} i64 @status
// CHECK: call i64 @llvm.bedrock.read.status()
uint64_t status(void) { return __bedrock_read_status(); }
