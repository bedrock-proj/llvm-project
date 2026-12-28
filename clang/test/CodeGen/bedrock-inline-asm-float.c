// REQUIRES: bedrock-registered-target
// RUN: %clang_cc1 -triple bedrock -O1 -emit-llvm -o - %s | FileCheck %s --check-prefix=IR
// RUN: %clang_cc1 -triple bedrock -O1 -S -o - %s | FileCheck %s --check-prefix=ASM

// IR: call double asm "fsqrt.d $1, $0", "=f,f,~{f3}"(double %value)
// ASM-LABEL: root:
// ASM: fsqrt.d f0, f0
// ASM: ret
double root(double value) {
  double result;
  __asm__("fsqrt.d %1, %0" : "=f"(result) : "f"(value) : "f3");
  return result;
}
