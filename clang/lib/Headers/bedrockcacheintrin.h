/*===---- bedrockcacheintrin.h - Bedrock cache functions --------------------===
 *
 * Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
 * See https://llvm.org/LICENSE.txt for license information.
 * SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
 *
 *===-----------------------------------------------------------------------===
 */

#ifndef __BEDROCKCACHEINTRIN_H
#define __BEDROCKCACHEINTRIN_H

#include <stddef.h>
#include <stdint.h>

/* Always inline, so that a call is its instruction. */
#define __BEDROCK_FN                                                           \
  static __inline__ __attribute__((__always_inline__, __nodebug__))

/* Every function takes a range of bytes, and works on each block that has a
   byte of the range. CPUID gives the size of a block, which is a power of two. The
   selector is CACHE_TOPOLOGY, leaf 1. */
#define __BEDROCK_CACHE(name)                                                  \
  __BEDROCK_FN void __bedrock_##name(void *__address, size_t __length) {       \
    if (__length == 0)                                                         \
      return;                                                                  \
    uint64_t __size =                                                          \
        __builtin_bedrock_cpuid(UINT64_C(0x0000000200010001)) & 0xffff;        \
    char *__block =                                                            \
        (char *)__address - ((uint64_t)__address & (__size - 1));              \
    uint64_t __left = (uint64_t)((char *)__address - __block) + __length;      \
    for (;;) {                                                                 \
      __builtin_bedrock_##name##_block(__block);                               \
      if (__left <= __size)                                                    \
        return;                                                                \
      __left -= __size;                                                        \
      __block += __size;                                                       \
    }                                                                          \
  }

/* Writes back and invalidates. */
__BEDROCK_CACHE(flush_dcache)
/* Invalidates without a write back. */
__BEDROCK_CACHE(invalidate_dcache)
__BEDROCK_CACHE(invalidate_icache)
__BEDROCK_CACHE(writeback_dcache)
/* Makes instructions that the program wrote ready to run. */
__BEDROCK_CACHE(sync_cache)

#undef __BEDROCK_CACHE
#undef __BEDROCK_FN

#endif
