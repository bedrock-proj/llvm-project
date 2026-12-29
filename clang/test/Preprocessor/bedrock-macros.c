// RUN: %clang_cc1 -triple bedrock-unknown-elf -E -dM %s | FileCheck %s

// FMADD rounds once and is as fast as a multiplication and an addition.
// CHECK-DAG: #define __FP_FAST_FMA 1
// CHECK-DAG: #define __FP_FAST_FMAF 1
// CHECK-DAG: #define __bedrock__ 1
