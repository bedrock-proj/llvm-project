// REQUIRES: bedrock-registered-target
// RUN: %clang_cc1 -triple bedrock -std=c11 -ffreestanding -internal-isystem %S/../../lib/Headers -emit-llvm-only -verify %s

// The caller of a function of an extension must have the extension.

#include <bedrockintrin.h>

void without_extension(uint32_t *object) {
  __bedrock_wait_u32(object, 0); // expected-error {{requires target feature 'wait'}}
  (void)__bedrock_fsina_f32(1); // expected-error {{requires target feature 'fptransa'}}
}

__attribute__((target("wait"))) void with_extension(uint32_t *object) {
  __bedrock_wait_u32(object, 0);
}
