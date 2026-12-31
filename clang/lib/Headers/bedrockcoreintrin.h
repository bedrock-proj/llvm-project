/*===---- bedrockcoreintrin.h - Bedrock processor functions -----------------===
 *
 * Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
 * See https://llvm.org/LICENSE.txt for license information.
 * SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
 *
 *===-----------------------------------------------------------------------===
 */

#ifndef __BEDROCKCOREINTRIN_H
#define __BEDROCKCOREINTRIN_H

#include <stdint.h>

typedef enum __bedrock_performance_counter {
  __BEDROCK_PMC_CYCLE = 1,
  __BEDROCK_PMC_INSTRET = 2,
  __BEDROCK_PMC_PTWALK = 3
} __bedrock_performance_counter_t;

/* Always inline, so that a call is its instruction. */
#define __BEDROCK_FN                                                           \
  static __inline__ __attribute__((__always_inline__, __nodebug__))

/* The result of a CPUID selector. */
__BEDROCK_FN uint64_t __bedrock_cpuid(uint64_t __selector) {
  return __builtin_bedrock_cpuid(__selector);
}

/* The performance counter with a constant ID. */
#define __bedrock_rdpmc(counter) __builtin_bedrock_rdpmc(counter)

/* The timebase. */
__BEDROCK_FN uint64_t __bedrock_read_time(void) {
  return __builtin_bedrock_read_time();
}

__BEDROCK_FN uint16_t __bedrock_read_status(void) {
  return (uint16_t)__builtin_bedrock_read_status();
}

__BEDROCK_FN void __bedrock_breakpoint(void) {
  __builtin_bedrock_breakpoint();
}

/* Puts a constant 16-bit marker in the trace stream. */
#define __bedrock_trace(marker) __builtin_bedrock_trace(marker)

/* A short delay in a loop that waits for another processor. */
__BEDROCK_FN void __bedrock_relax(void) {
  __builtin_bedrock_relax();
}

/* The processor can run something else for a time. */
__BEDROCK_FN void __bedrock_yield(void) {
  __builtin_bedrock_yield();
}

/* Nothing after it runs ahead of it. CPUID tells if a processor has it. */
__BEDROCK_FN void __bedrock_speculation_fence(void) {
  __builtin_bedrock_speculation_fence();
}

#undef __BEDROCK_FN

#endif
