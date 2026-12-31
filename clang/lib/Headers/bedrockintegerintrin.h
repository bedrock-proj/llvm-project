/*===---- bedrockintegerintrin.h - Bedrock integer functions ----------------===
 *
 * Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
 * See https://llvm.org/LICENSE.txt for license information.
 * SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
 *
 *===-----------------------------------------------------------------------===
 */

#ifndef __BEDROCKINTEGERINTRIN_H
#define __BEDROCKINTEGERINTRIN_H

#include <stdint.h>

/* Always inline, so that a call is its instruction. */
#define __BEDROCK_FN                                                           \
  static __inline__ __attribute__((__always_inline__, __nodebug__))

/* The low half of the carryless product. */
__BEDROCK_FN uint8_t __bedrock_clmul_u8(uint8_t __left, uint8_t __right) {
  return (uint8_t)__builtin_bedrock_clmul_u8(__left, __right);
}

__BEDROCK_FN uint16_t __bedrock_clmul_u16(uint16_t __left, uint16_t __right) {
  return (uint16_t)__builtin_bedrock_clmul_u16(__left, __right);
}

__BEDROCK_FN uint32_t __bedrock_clmul_u32(uint32_t __left, uint32_t __right) {
  return (uint32_t)__builtin_bedrock_clmul_u32(__left, __right);
}

__BEDROCK_FN uint64_t __bedrock_clmul_u64(uint64_t __left, uint64_t __right) {
  return (uint64_t)__builtin_bedrock_clmul_u64(__left, __right);
}

/* The high half. */
__BEDROCK_FN uint64_t __bedrock_clmulh_u64(uint64_t __left, uint64_t __right) {
  return __builtin_bedrock_clmulh_u64(__left, __right);
}

/* CRC-32 of more data, without the first and the last XOR. CPUID tells if a
   processor has it. */
__BEDROCK_FN uint32_t __bedrock_crc32_u8(uint32_t __crc, uint8_t __data) {
  return (uint32_t)__builtin_bedrock_crc32_u8(__crc, __data);
}

__BEDROCK_FN uint32_t __bedrock_crc32_u16(uint32_t __crc, uint16_t __data) {
  return (uint32_t)__builtin_bedrock_crc32_u16(__crc, __data);
}

__BEDROCK_FN uint32_t __bedrock_crc32_u32(uint32_t __crc, uint32_t __data) {
  return (uint32_t)__builtin_bedrock_crc32_u32(__crc, __data);
}

__BEDROCK_FN uint32_t __bedrock_crc32_u64(uint32_t __crc, uint64_t __data) {
  return (uint32_t)__builtin_bedrock_crc32_u64(__crc, __data);
}

/* CRC-32C of more data, without the first and the last XOR. CPUID tells if a
   processor has it. */
__BEDROCK_FN uint32_t __bedrock_crc32c_u8(uint32_t __crc, uint8_t __data) {
  return (uint32_t)__builtin_bedrock_crc32c_u8(__crc, __data);
}

__BEDROCK_FN uint32_t __bedrock_crc32c_u16(uint32_t __crc, uint16_t __data) {
  return (uint32_t)__builtin_bedrock_crc32c_u16(__crc, __data);
}

__BEDROCK_FN uint32_t __bedrock_crc32c_u32(uint32_t __crc, uint32_t __data) {
  return (uint32_t)__builtin_bedrock_crc32c_u32(__crc, __data);
}

__BEDROCK_FN uint32_t __bedrock_crc32c_u64(uint32_t __crc, uint64_t __data) {
  return (uint32_t)__builtin_bedrock_crc32c_u64(__crc, __data);
}

#undef __BEDROCK_FN

#endif
