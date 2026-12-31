/*===---- bedrockfpintrin.h - Bedrock floating-point functions --------------===
 *
 * Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
 * See https://llvm.org/LICENSE.txt for license information.
 * SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
 *
 *===-----------------------------------------------------------------------===
 */

#ifndef __BEDROCKFPINTRIN_H
#define __BEDROCKFPINTRIN_H

#include <stdint.h>

/* Always inline, so that a call is its instruction. */
#define __BEDROCK_FN                                                           \
  static __inline__ __attribute__((__always_inline__, __nodebug__))

#define __BEDROCK_FPTRANSA_FN                                                  \
  static __inline__ __attribute__((__always_inline__, __nodebug__,             \
                                   __target__("fptransa")))

__BEDROCK_FN uint16_t __bedrock_read_fstatus(void) {
  return (uint16_t)__builtin_bedrock_read_fstatus();
}

__BEDROCK_FN void __bedrock_write_fstatus(uint16_t __value) {
  __builtin_bedrock_write_fstatus(__value);
}

__BEDROCK_FN uint16_t __bedrock_read_fflags(void) {
  return (uint16_t)__builtin_bedrock_read_fflags();
}

__BEDROCK_FN void __bedrock_write_fflags(uint16_t __value) {
  __builtin_bedrock_write_fflags(__value);
}

/* One bit for the class and the sign of the value. */
__BEDROCK_FN uint16_t __bedrock_fclass_f32(float __value) {
  return (uint16_t)__builtin_bedrock_fclass_f32(__value);
}

__BEDROCK_FN uint16_t __bedrock_fclass_f64(double __value) {
  return (uint16_t)__builtin_bedrock_fclass_f64(__value);
}

/* The approximate functions. The standard library functions do not use them. */
#define __BEDROCK_APPROXIMATE(name)                                            \
  __BEDROCK_FPTRANSA_FN float __bedrock_##name##_f32(float __value) {          \
    return __builtin_bedrock_##name##_f32(__value);                            \
  }                                                                            \
  __BEDROCK_FPTRANSA_FN double __bedrock_##name##_f64(double __value) {        \
    return __builtin_bedrock_##name##_f64(__value);                            \
  }

__BEDROCK_APPROXIMATE(facosa)
__BEDROCK_APPROXIMATE(fasina)
__BEDROCK_APPROXIMATE(fatana)
__BEDROCK_APPROXIMATE(fatanha)
__BEDROCK_APPROXIMATE(fcosa)
__BEDROCK_APPROXIMATE(fcosha)
__BEDROCK_APPROXIMATE(fetoxa)
__BEDROCK_APPROXIMATE(fetoxm1a)
__BEDROCK_APPROXIMATE(flog10a)
__BEDROCK_APPROXIMATE(flog2a)
__BEDROCK_APPROXIMATE(flogna)
__BEDROCK_APPROXIMATE(flognp1a)
__BEDROCK_APPROXIMATE(fsina)
__BEDROCK_APPROXIMATE(fsinha)
__BEDROCK_APPROXIMATE(ftana)
__BEDROCK_APPROXIMATE(ftanha)
__BEDROCK_APPROXIMATE(ftentoxa)
__BEDROCK_APPROXIMATE(ftwotoxa)

__BEDROCK_FPTRANSA_FN void
__bedrock_fsincosa_f32(float __value, float *__sine, float *__cosine) {
  __builtin_bedrock_fsincosa_f32(__value, __sine, __cosine);
}

__BEDROCK_FPTRANSA_FN void
__bedrock_fsincosa_f64(double __value, double *__sine, double *__cosine) {
  __builtin_bedrock_fsincosa_f64(__value, __sine, __cosine);
}

#undef __BEDROCK_APPROXIMATE
#undef __BEDROCK_FN
#undef __BEDROCK_FPTRANSA_FN

#endif
