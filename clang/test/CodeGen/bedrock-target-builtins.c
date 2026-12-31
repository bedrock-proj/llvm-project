// REQUIRES: bedrock-registered-target
// RUN: %clang_cc1 -triple bedrock -std=c11 -ffreestanding -O1 -target-feature +wait -target-feature +fptransa -target-feature +vector -internal-isystem %S/../../lib/Headers -S -o - %s | FileCheck %s

#include <bedrockintrin.h>
#include <bedrocksystemintrin.h>

// CHECK-LABEL: core:
// CHECK: cpuid r
// CHECK: rdpmc 3, r
// CHECK: rdtime r
// CHECK: rdstatus r
// CHECK: bkpt
// CHECK: trace 65535
// CHECK: relax
// CHECK: yield
// CHECK: specfence
uint64_t core(uint64_t selector) {
  uint64_t sum = __bedrock_cpuid(selector);
  sum += __bedrock_rdpmc(__BEDROCK_PMC_PTWALK);
  sum += __bedrock_read_time();
  sum += __bedrock_read_status();
  __bedrock_breakpoint();
  __bedrock_trace(65535);
  __bedrock_relax();
  __bedrock_yield();
  __bedrock_speculation_fence();
  return sum;
}

// CHECK-LABEL: integer:
// CHECK-DAG: clmulh.q r
// CHECK-DAG: crc32.b r
// CHECK-DAG: crc32.w r
// CHECK-DAG: crc32.l r
// CHECK-DAG: crc32.q r
// CHECK-DAG: crc32c.b r
// CHECK-DAG: crc32c.w r
// CHECK-DAG: crc32c.l r
// CHECK-DAG: crc32c.q r
// CHECK: ret
uint64_t integer(uint32_t crc, uint64_t a, uint64_t b) {
  crc = __bedrock_crc32_u8(crc, a);
  crc = __bedrock_crc32_u16(crc, a);
  crc = __bedrock_crc32_u32(crc, a);
  crc = __bedrock_crc32_u64(crc, a);
  crc = __bedrock_crc32c_u8(crc, a);
  crc = __bedrock_crc32c_u16(crc, a);
  crc = __bedrock_crc32c_u32(crc, a);
  crc = __bedrock_crc32c_u64(crc, a);
  return crc + __bedrock_clmulh_u64(a, b);
}

// An access stays on its side of a fence.
// CHECK-LABEL: fences:
// CHECK: mov.l 1, [r0]
// CHECK: wfence
// CHECK: mov.l 2, [r0]
// CHECK: rfence
// CHECK: mov.l 3, [r0]
// CHECK: afence
// CHECK: mov.l 4, [r0]
void fences(uint32_t *p) {
  *p = 1;
  __bedrock_write_fence();
  *p = 2;
  __bedrock_read_fence();
  *p = 3;
  __bedrock_address_fence();
  *p = 4;
}

// CHECK-LABEL: nontemporal:
// CHECK-DAG: movnt.b r4, [r0]
// CHECK-DAG: movnt.w r4, [r1]
// CHECK-DAG: movnt.l r4, [r2]
// CHECK-DAG: movnt.q r4, [r3 + 8]
void nontemporal(uint8_t *b, uint16_t *w, uint32_t *l, uint64_t *q,
                 uint64_t value) {
  __bedrock_nontemporal_store_u8(b, value);
  __bedrock_nontemporal_store_u16(w, value);
  __bedrock_nontemporal_store_u32(l, value);
  __bedrock_nontemporal_store_u64(q + 1, value);
}

// CHECK-LABEL: wait:
// CHECK: wait.b r{{[0-9]+}}, [r0]
// CHECK: wait.w r{{[0-9]+}}, [r0]
// CHECK: wait.l r{{[0-9]+}}, [r0]
// CHECK: wait.q r{{[0-9]+}}, [r0]
// CHECK: wake [r0]
void wait(void *p, uint64_t expected) {
  __bedrock_wait_u8(p, expected);
  __bedrock_wait_u16(p, expected);
  __bedrock_wait_u32(p, expected);
  __bedrock_wait_u64(p, expected);
  __bedrock_wake(p);
}

// CHECK-LABEL: fp:
// CHECK: rdfflags r
// CHECK: wrfflags r
// CHECK-DAG: fclass.s f0, r
// CHECK-DAG: fclass.d f1, r
// CHECK: ret
uint64_t fp(float s, double d, uint16_t flags) {
  uint64_t old = __bedrock_read_fflags();
  __bedrock_write_fflags(flags);
  return old + __bedrock_fclass_f32(s) + __bedrock_fclass_f64(d);
}

// CHECK-LABEL: vector_length:
// CHECK: rdvstatus r
// CHECK-NOT: rdvstatus
// CHECK: ret
uint64_t vector_length(void) {
  return __bedrock_read_vstatus() + __bedrock_read_vstatus();
}

#define APPROXIMATE(NAME)                                                      \
  float NAME##_s(float x) { return __bedrock_##NAME##_f32(x); }                \
  double NAME##_d(double x) { return __bedrock_##NAME##_f64(x); }
// CHECK-LABEL: facosa_s:
// CHECK: facosa.s f0, f0
// CHECK-LABEL: facosa_d:
// CHECK: facosa.d f0, f0
APPROXIMATE(facosa)
// CHECK: fasina.s f0, f0
// CHECK: fasina.d f0, f0
APPROXIMATE(fasina)
// CHECK: fatana.s f0, f0
// CHECK: fatana.d f0, f0
APPROXIMATE(fatana)
// CHECK: fatanha.s f0, f0
// CHECK: fatanha.d f0, f0
APPROXIMATE(fatanha)
// CHECK: fcosa.s f0, f0
// CHECK: fcosa.d f0, f0
APPROXIMATE(fcosa)
// CHECK: fcosha.s f0, f0
// CHECK: fcosha.d f0, f0
APPROXIMATE(fcosha)
// CHECK: fetoxa.s f0, f0
// CHECK: fetoxa.d f0, f0
APPROXIMATE(fetoxa)
// CHECK: fetoxm1a.s f0, f0
// CHECK: fetoxm1a.d f0, f0
APPROXIMATE(fetoxm1a)
// CHECK: flog10a.s f0, f0
// CHECK: flog10a.d f0, f0
APPROXIMATE(flog10a)
// CHECK: flog2a.s f0, f0
// CHECK: flog2a.d f0, f0
APPROXIMATE(flog2a)
// CHECK: flogna.s f0, f0
// CHECK: flogna.d f0, f0
APPROXIMATE(flogna)
// CHECK: flognp1a.s f0, f0
// CHECK: flognp1a.d f0, f0
APPROXIMATE(flognp1a)
// CHECK: fsina.s f0, f0
// CHECK: fsina.d f0, f0
APPROXIMATE(fsina)
// CHECK: fsinha.s f0, f0
// CHECK: fsinha.d f0, f0
APPROXIMATE(fsinha)
// CHECK: ftana.s f0, f0
// CHECK: ftana.d f0, f0
APPROXIMATE(ftana)
// CHECK: ftanha.s f0, f0
// CHECK: ftanha.d f0, f0
APPROXIMATE(ftanha)
// CHECK: ftentoxa.s f0, f0
// CHECK: ftentoxa.d f0, f0
APPROXIMATE(ftentoxa)
// CHECK: ftwotoxa.s f0, f0
// CHECK: ftwotoxa.d f0, f0
APPROXIMATE(ftwotoxa)

// CHECK-LABEL: sine_cosine:
// CHECK: fsincosa.s f0, [[S:f[0-9]+]], [[C:f[0-9]+]]
// CHECK-DAG: fmov.s [[S]], [r0]
// CHECK-DAG: fmov.s [[C]], [r1]
void sine_cosine(float x, float *s, float *c) {
  __bedrock_fsincosa_f32(x, s, c);
}

// CHECK-LABEL: sine_cosine_d:
// CHECK: fsincosa.d f0, [[S:f[0-9]+]], [[C:f[0-9]+]]
// CHECK-DAG: fmov.d [[S]], [r0]
// CHECK-DAG: fmov.d [[C]], [r1]
void sine_cosine_d(double x, double *s, double *c) {
  __bedrock_fsincosa_f64(x, s, c);
}

// One instruction for each block, in a loop that starts at the first block.
// CHECK-LABEL: cache:
// CHECK: cpuid r
// CHECK: flshdcache [r
// CHECK: invdcache [r
// CHECK: invicache [r
// CHECK: wrbkdcache [r
// CHECK: synccache [r
void cache(void *p, size_t length) {
  __bedrock_flush_dcache(p, length);
  __bedrock_invalidate_dcache(p, length);
  __bedrock_invalidate_icache(p, length);
  __bedrock_writeback_dcache(p, length);
  __bedrock_sync_cache(p, length);
}

// CHECK-LABEL: empty_range:
// CHECK-NOT: cpuid
// CHECK-NOT: flshdcache
// CHECK: ret
void empty_range(void *p) { __bedrock_flush_dcache(p, 0); }

// CHECK-LABEL: translation:
// CHECK: invtlb
// CHECK: invpage r0
// CHECK: invasid 7
// CHECK: swpt r1
// CHECK: swpta r1, r2
void translation(uint64_t linear, uint64_t ptcr, uint16_t asid) {
  __bedrock_invalidate_tlb();
  __bedrock_invalidate_page(linear);
  __bedrock_invalidate_asid(7);
  __bedrock_switch_page_table(ptcr);
  __bedrock_switch_page_table_asid(ptcr, asid);
}

// CHECK-LABEL: physical:
// CHECK: vtop r0, [[P:r[0-9]+]]
// CHECK-NEXT: seteq r
uint64_t physical(uint64_t linear) {
  __bedrock_query_result_t result = __bedrock_virtual_to_physical(linear);
  return result.valid ? result.value : 1;
}

// CHECK-LABEL: descriptor:
// CHECK: ptquery 2, r0, [[P:r[0-9]+]]
// CHECK-NEXT: seteq r
uint64_t descriptor(uint64_t linear) {
  __bedrock_query_result_t result = __bedrock_page_table_query(2, linear);
  return result.valid ? result.value : 1;
}

// A store before the change of STATUS stays before it.
// CHECK-LABEL: control:
// CHECK: mov.l 1, [r2]
// CHECK: wrstatus r0
// CHECK: mov.l 2, [r2]
// CHECK: tarm r1, r3
// CHECK: tcancel
// CHECK: halt
// CHECK: reset
void control(uint16_t status, uint64_t deadline, uint32_t *p,
             uint64_t identity) {
  *p = 1;
  __bedrock_write_status(status);
  *p = 2;
  __bedrock_timer_arm(deadline, identity);
  __bedrock_timer_cancel();
  __bedrock_halt();
  __bedrock_reset();
}
