#ifndef __BEDROCKCOREINTRIN_H
#define __BEDROCKCOREINTRIN_H

#include <stdint.h>

static __inline__ uint16_t __bedrock_read_status(void) {
  return __builtin_bedrock_read_status();
}

#endif
