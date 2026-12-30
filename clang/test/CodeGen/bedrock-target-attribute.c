// A function can use an extension, and the extensions that it depends on.
// RUN: %clang_cc1 -triple bedrock-unknown-elf -emit-llvm -o - %s | FileCheck %s --check-prefix=ATTRIBUTE
// ATTRIBUTE: "target-features"="+vector,+vectorfp"
__attribute__((target("vectorfp"))) void f(void) {}
