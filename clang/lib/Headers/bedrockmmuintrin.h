/*===---- bedrockmmuintrin.h - Bedrock address translation functions --------===
 *
 * Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
 * See https://llvm.org/LICENSE.txt for license information.
 * SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
 *
 *===-----------------------------------------------------------------------===
 */

#ifndef __BEDROCKMMUINTRIN_H
#define __BEDROCKMMUINTRIN_H

#include <stdbool.h>
#include <stdint.h>

/* The result of a query, and if it is valid. */
typedef struct __bedrock_query_result {
  uint64_t value;
  bool valid;
} __bedrock_query_result_t;

/* Always inline, so that a call is its instruction. */
#define __BEDROCK_FN                                                           \
  static __inline__ __attribute__((__always_inline__, __nodebug__))

__BEDROCK_FN void __bedrock_invalidate_tlb(void) {
  __builtin_bedrock_invalidate_tlb();
}

/* Takes a linear address. */
__BEDROCK_FN void __bedrock_invalidate_page(uint64_t __linear) {
  __builtin_bedrock_invalidate_page(__linear);
}

/* Takes a constant ASID. */
#define __bedrock_invalidate_asid(asid) __builtin_bedrock_invalidate_asid(asid)

__BEDROCK_FN void __bedrock_switch_page_table(uint64_t __ptcr) {
  __builtin_bedrock_switch_page_table(__ptcr);
}

__BEDROCK_FN void
__bedrock_switch_page_table_asid(uint64_t __ptcr, uint16_t __asid) {
  __builtin_bedrock_switch_page_table_asid(__ptcr, __asid);
}

/* The physical address of a linear address. */
__BEDROCK_FN __bedrock_query_result_t
__bedrock_virtual_to_physical(uint64_t __linear) {
  __bedrock_query_result_t __result;
  __result.valid =
      __builtin_bedrock_virtual_to_physical(__linear, &__result.value);
  return __result;
}

/* The descriptor of a linear address at a constant level, 1 to 4. The value is
   the raw descriptor also when it is not valid, or 0 when the walk does not
   reach it. */
#define __bedrock_page_table_query(level, linear)                              \
  __extension__({                                                              \
    __bedrock_query_result_t __result;                                         \
    __result.valid = __builtin_bedrock_page_table_query((level), (linear),     \
                                                        &__result.value);      \
    __result;                                                                  \
  })

#undef __BEDROCK_FN

#endif
