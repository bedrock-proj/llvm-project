// REQUIRES: bedrock-registered-target
// RUN: %clang_cc1 -triple bedrock-unknown-elf -target-feature +vector -fsyntax-only -verify %s
// RUN: %clang_cc1 -triple bedrock-unknown-elf -target-feature +vector -target-feature +vectorfp -fsyntax-only -verify %s
// RUN: %clang_cc1 -triple bedrock-unknown-elf -fsyntax-only -verify=none -DNONE %s

#ifdef NONE

void variable(void) {
  __bedrock_vint8_t v; // none-error {{type '__bedrock_vint8_t' needs the VECTOR extension of Bedrock}}
}
void argument(__bedrock_predicate_t p) {} // none-error {{type '__bedrock_predicate_t' needs the VECTOR extension of Bedrock}}

__attribute__((target("vector"))) __bedrock_vint8_t in_function(__bedrock_vint8_t v) {
  __bedrock_vint8_t w = v;
  return w;
}

#else

#pragma clang diagnostic ignored "-Wunused-value"

typedef __INT32_TYPE__ int32_t;

struct member {
  __bedrock_vint32_t v; // expected-error {{field has sizeless type '__bedrock_vint32_t'}}
};
int size = sizeof(__bedrock_vint32x2_t); // expected-error {{invalid application of 'sizeof' to sizeless type '__bedrock_vint32x2_t'}}

__bedrock_vint32_t constants(__bedrock_predicate_t p, __bedrock_vint32_t v, __bedrock_vint32x3_t t, int n) {
  __bedrock_vint32_t w = v;
  __bedrock_vuint32_t u = v; // expected-error {{initializing '__bedrock_vuint32_t' with an expression of incompatible type '__bedrock_vint32_t'}}
  __builtin_bedrock_vslice_s32(p, v, v, 63);
  __builtin_bedrock_vslice_s32(p, v, v, 64); // expected-error {{argument value 64 is outside the valid range [0, 63]}}
  __builtin_bedrock_vslideup_s32(p, v, n);   // expected-error {{argument to '__builtin_bedrock_vslideup_s32' must be a constant integer}}
  __builtin_bedrock_vecadd_b32(1, -128);
  __builtin_bedrock_vecadd_b32(1, 128); // expected-error {{argument value 128 is outside the valid range [-128, 127]}}
  __builtin_bedrock_vget3_s32(t, 2);
  return __builtin_bedrock_vget3_s32(t, 3); // expected-error {{argument value 3 is outside the valid range [0, 2]}}
}

__bedrock_vfloat32_t floats(__bedrock_predicate_t p, __bedrock_vfloat32_t v) {
  __bedrock_vfloat32_t w = __builtin_bedrock_vmov_f32(p, v, v);
  return __builtin_bedrock_vfadd_f32(p, v, w); // No error here, because the front end checks features when it emits code.
}

#endif
