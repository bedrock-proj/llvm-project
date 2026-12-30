// A function can use an extension, and the extensions that it depends on.
// RUN: %clang_cc1 -triple bedrock-unknown-elf -emit-llvm -o - %s | FileCheck %s --check-prefix=ATTRIBUTE
// ATTRIBUTE: attributes #0 = {{.*}} vscale_range(1,16)
// ATTRIBUTE-SAME: "target-features"="+vector,+vectorfp"
__attribute__((target("vectorfp"))) void f(void) {}
