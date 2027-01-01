#ifndef __BEDROCKSYSREGINTRIN_H
#define __BEDROCKSYSREGINTRIN_H

#include <bedrockconstants.h>
#include <stdint.h>

#define __BEDROCK_SEGMENT_IMAGE(base_page, exponent, mantissa, bounds_only)    \
  (((uint64_t)(base_page) << __BEDROCK_SEGMENT_BASE_PAGE_SHIFT) |              \
   (((uint64_t)(exponent) << __BEDROCK_SEGMENT_E_SHIFT) &                      \
    __BEDROCK_SEGMENT_E_MASK) |                                                \
   (((uint64_t)(mantissa) << __BEDROCK_SEGMENT_M_SHIFT) &                      \
    __BEDROCK_SEGMENT_M_MASK) |                                                \
   ((bounds_only) ? __BEDROCK_SEGMENT_B : UINT64_C(0)))

#define __BEDROCK_SEGMENT_IMAGE_FOR_BASE(base, exponent, mantissa,             \
                                         bounds_only)                          \
  __BEDROCK_SEGMENT_IMAGE(                                                     \
      (uint64_t)(base) >> __BEDROCK_SEGMENT_BASE_PAGE_SHIFT, exponent,         \
      mantissa, bounds_only)

#define __BEDROCK_SEGMENT_DISABLED UINT64_C(0)

static __inline__ void __bedrock_write_status(uint16_t value) {
  __builtin_bedrock_write_status(value);
}

#define __bedrock_read_control_register(selector)                              \
  __builtin_bedrock_read_control_register(selector)
#define __bedrock_write_control_register(selector, value)                      \
  __builtin_bedrock_write_control_register(selector, value)
#define __bedrock_read_segment_register(selector)                              \
  __builtin_bedrock_read_segment_register(selector)
#define __bedrock_read_code_segment() __builtin_bedrock_read_code_segment()
#define __bedrock_write_segment_register(selector, image)                      \
  __builtin_bedrock_write_segment_register(selector, image)

#endif
