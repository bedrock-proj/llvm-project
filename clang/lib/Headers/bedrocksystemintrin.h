/*===---- bedrocksystemintrin.h - Bedrock functions for supervisor mode -----===
 *
 * Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
 * See https://llvm.org/LICENSE.txt for license information.
 * SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
 *
 *===-----------------------------------------------------------------------===
 */

#ifndef __BEDROCKSYSTEMINTRIN_H
#define __BEDROCKSYSTEMINTRIN_H

#include <bedrockcacheintrin.h>
#include <bedrockmmuintrin.h>
#include <bedrocksysregintrin.h>
#include <stdint.h>

/* Always inline, so that a call is its instruction. */
#define __BEDROCK_FN                                                           \
  static __inline__ __attribute__((__always_inline__, __nodebug__))

/* Posts the interrupt identity when the timebase reaches the deadline. */
__BEDROCK_FN void
__bedrock_timer_arm(uint64_t __deadline, uint64_t __identity) {
  __builtin_bedrock_timer_arm(__deadline, __identity);
}

__BEDROCK_FN void __bedrock_timer_cancel(void) {
  __builtin_bedrock_timer_cancel();
}

/* Stops until an interrupt. */
__BEDROCK_FN void __bedrock_halt(void) {
  __builtin_bedrock_halt();
}

__BEDROCK_FN void __bedrock_reset(void) {
  __builtin_bedrock_reset();
}

#undef __BEDROCK_FN

#endif
