// REQUIRES: bedrock-registered-target
// RUN: %clang --target=bedrock-unknown-elf -mvector -mvectorfp -ffreestanding -O2 -S -o - %s | FileCheck %s

// Each function is its instruction. This has one function for each way to lower
// one.

#include <bedrockvectorintrin.h>

// CHECK-LABEL: two:
// CHECK-NEXT: %bb.0
// CHECK-NEXT: vsub.w p0, v1, v0
// CHECK-NEXT: ret
__bedrock_vint16_t two(__bedrock_predicate_t p, __bedrock_vint16_t a, __bedrock_vint16_t b) { return __bedrock_vsub_s16(p, a, b); }

// CHECK-LABEL: one:
// CHECK: vneg.l p0, v1
// CHECK-NEXT: vmov.l p0, v1, v0
// CHECK-NEXT: ret
__bedrock_vint32_t one(__bedrock_predicate_t p, __bedrock_vint32_t a, __bedrock_vint32_t b) { return __bedrock_vneg_s32(p, a, b); }

// CHECK-LABEL: one_in_place:
// CHECK-NEXT: %bb.0
// CHECK-NEXT: vfsqrt.h p0, v0
// CHECK-NEXT: ret
__bedrock_vfloat16_t one_in_place(__bedrock_predicate_t p, __bedrock_vfloat16_t a) { return __bedrock_vfsqrt_f16(p, a, a); }

// CHECK-LABEL: change:
// CHECK: vtruncb.q p0, v1, v0
__bedrock_vuint8_t change(__bedrock_predicate_t p, __bedrock_vuint8_t a, __bedrock_vuint64_t b) { return __bedrock_vtruncb_u8_u64(p, a, b); }

// CHECK-LABEL: compare:
// CHECK: vfcmpuge.d p0, v0, v1, p0
__bedrock_predicate_t compare(__bedrock_predicate_t p, __bedrock_vfloat64_t a, __bedrock_vfloat64_t b) { return __bedrock_vfcmpuge_f64(p, a, b); }

// CHECK-LABEL: half_scalars:
// CHECK-NEXT: %bb.0
// CHECK-NEXT: vfredadd.h p0, v0, f0
// CHECK-NEXT: ret
_Float16 half_scalars(__bedrock_predicate_t p, _Float16 x, __bedrock_vfloat16_t a) { return __bedrock_vfredadd_f16(p, x, a); }

// CHECK-LABEL: constant:
// CHECK: vslice.b p0, v1, 63, v0
__bedrock_vint8_t constant(__bedrock_predicate_t p, __bedrock_vint8_t a, __bedrock_vint8_t b) { return __bedrock_vslice_s8(p, a, b, 63); }

// CHECK-LABEL: tuple:
// CHECK: vmovuzip.l p0, [r0], vtrio0
// CHECK: vmovzip.l p0, vtrio0, [r1]
void tuple(__bedrock_predicate_t p, const float *a, float *b) { __bedrock_vmovzip3_f32(p, __bedrock_vmovuzip3_f32(p, a), b); }

// CHECK-LABEL: gather:
// CHECK: vgather.l p0, p{{[0-9]+}}, [v1], v{{[0-9]+}}
__bedrock_vint32_t gather(__bedrock_predicate_t p, __bedrock_vint32_t a, __bedrock_vuint32_t at) { return __bedrock_vgather_address_s32(p, a, at); }

// CHECK-LABEL: test:
// CHECK-NEXT: %bb.0
// CHECK-NEXT: ptest p0, p1
// CHECK-NEXT: seteq r0
// CHECK-NEXT: ret
int test(__bedrock_predicate_t g, __bedrock_predicate_t p) { return __bedrock_ptest_none(g, p); }

// CHECK-LABEL: loop:
// CHECK: [[BODY:\.LBB[0-9_]+]]:
// CHECK: vmovz.b
// CHECK: ploop.b r{{[0-9]+}}, r{{[0-9]+}}, p{{[0-9]+}}, [[BODY]]
void loop(int8_t *a, uint64_t n) {
  __bedrock_predicate_t p;
  __bedrock_for_ploop_b8(p, n) {
    __bedrock_vint8_t v = __bedrock_vmovz_s8(p, a);
    __bedrock_vmov_store_s8(p, __bedrock_vnot_s8(p, v, v), a);
    a += __bedrock_vecnt_b8();
  }
}
