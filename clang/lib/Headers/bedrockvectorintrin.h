/*===---- bedrockvectorintrin.h - Bedrock vector functions ------------------===
 *
 * Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
 * See https://llvm.org/LICENSE.txt for license information.
 * SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
 *
 *===-----------------------------------------------------------------------===
 */

#ifndef __BEDROCKVECTORINTRIN_H
#define __BEDROCKVECTORINTRIN_H

#include <stdint.h>

/* Always inline, so that a call is its instruction. */
#define __BEDROCK_VECTOR_FN                                                    \
  static __inline__ __attribute__((__always_inline__, __nodebug__,             \
                                   __target__("vector")))

/* The vector length does not change while a program runs. */
__BEDROCK_VECTOR_FN uint16_t __bedrock_read_vstatus(void) {
  return (uint16_t)__builtin_bedrock_read_vstatus();
}

#undef __BEDROCK_VECTOR_FN

#endif
