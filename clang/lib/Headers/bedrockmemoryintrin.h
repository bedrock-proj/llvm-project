/*===---- bedrockmemoryintrin.h - Bedrock memory functions ------------------===
 *
 * Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
 * See https://llvm.org/LICENSE.txt for license information.
 * SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
 *
 *===-----------------------------------------------------------------------===
 */

#ifndef __BEDROCKMEMORYINTRIN_H
#define __BEDROCKMEMORYINTRIN_H

#include <stdint.h>

/* Always inline, so that a call is its instruction. */
#define __BEDROCK_FN                                                           \
  static __inline__ __attribute__((__always_inline__, __nodebug__))

#define __BEDROCK_WAIT_FN                                                      \
  static __inline__ __attribute__((__always_inline__, __nodebug__,             \
                                   __target__("wait")))

/* Orders reads. */
__BEDROCK_FN void __bedrock_read_fence(void) {
  __builtin_bedrock_read_fence();
}

/* Orders writes. */
__BEDROCK_FN void __bedrock_write_fence(void) {
  __builtin_bedrock_write_fence();
}

/* Orders every access. */
__BEDROCK_FN void __bedrock_address_fence(void) {
  __builtin_bedrock_address_fence();
}

/* A store of data that the program does not use again soon. It is no fence. */
__BEDROCK_FN void
__bedrock_nontemporal_store_u8(uint8_t *__destination, uint8_t __value) {
  __builtin_nontemporal_store(__value, __destination);
}

__BEDROCK_FN void
__bedrock_nontemporal_store_u16(uint16_t *__destination, uint16_t __value) {
  __builtin_nontemporal_store(__value, __destination);
}

__BEDROCK_FN void
__bedrock_nontemporal_store_u32(uint32_t *__destination, uint32_t __value) {
  __builtin_nontemporal_store(__value, __destination);
}

__BEDROCK_FN void
__bedrock_nontemporal_store_u64(uint64_t *__destination, uint64_t __value) {
  __builtin_nontemporal_store(__value, __destination);
}

/* Waits for a wake of the address, or for less, while the object has the value.
   The read of the object is an acquire. */
__BEDROCK_WAIT_FN void
__bedrock_wait_u8(const volatile uint8_t *__object, uint8_t __expected) {
  __builtin_bedrock_wait_u8(__object, __expected);
}

__BEDROCK_WAIT_FN void
__bedrock_wait_u16(const volatile uint16_t *__object, uint16_t __expected) {
  __builtin_bedrock_wait_u16(__object, __expected);
}

__BEDROCK_WAIT_FN void
__bedrock_wait_u32(const volatile uint32_t *__object, uint32_t __expected) {
  __builtin_bedrock_wait_u32(__object, __expected);
}

__BEDROCK_WAIT_FN void
__bedrock_wait_u64(const volatile uint64_t *__object, uint64_t __expected) {
  __builtin_bedrock_wait_u64(__object, __expected);
}

__BEDROCK_WAIT_FN void __bedrock_wake(const volatile void *__address) {
  __builtin_bedrock_wake(__address);
}

#undef __BEDROCK_FN
#undef __BEDROCK_WAIT_FN

#endif
