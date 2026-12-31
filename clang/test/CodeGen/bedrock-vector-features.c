// REQUIRES: bedrock-registered-target
// RUN: %clang_cc1 -triple bedrock-unknown-elf -target-feature +vector -emit-llvm -o /dev/null -DBUILTIN -verify=builtin %s
// RUN: %clang_cc1 -triple bedrock-unknown-elf -target-feature +vector -emit-llvm -o /dev/null -DFUNCTION -verify=function %s
// RUN: %clang_cc1 -triple bedrock-unknown-elf -target-feature +vector -emit-llvm -o /dev/null -verify=none %s
// none-no-diagnostics

#include <bedrockvectorintrin.h>

__bedrock_vfloat32_t move(__bedrock_predicate_t p, __bedrock_vfloat32_t v) {
  return __bedrock_vmov_f32(p, v, v);
}
#ifdef BUILTIN
__bedrock_vfloat32_t builtin(__bedrock_predicate_t p, __bedrock_vfloat32_t v) {
  return __builtin_bedrock_vfadd_f32(p, v, v); // builtin-error {{'__builtin_bedrock_vfadd_f32' needs target feature vectorfp}}
}
#endif
#ifdef FUNCTION
__bedrock_vfloat32_t function(__bedrock_predicate_t p, __bedrock_vfloat32_t v) {
  return __bedrock_vfadd_f32(p, v, v); // function-error {{always_inline function '__bedrock_vfadd_f32' requires target feature 'vectorfp', but would be inlined into function 'function' that is compiled without support for 'vectorfp'}}
}
#endif
__attribute__((target("vectorfp"))) __bedrock_vfloat32_t
in_function(__bedrock_predicate_t p, __bedrock_vfloat32_t v) {
  return __bedrock_vfadd_f32(p, v, v);
}
