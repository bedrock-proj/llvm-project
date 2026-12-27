// REQUIRES: bedrock-registered-target
// RUN: %clang_cc1 -triple bedrock -O2 -S -o - %s | FileCheck %s

typedef unsigned char u8;
typedef unsigned int u32;
typedef unsigned long long u64;

#define FB_BASE 15728640ULL
#define SCREEN_WIDTH 320U
#define SCREEN_HEIGHT 200U

void clear_volatile(u32 color) {
// CHECK-LABEL: clear_volatile:
// CHECK: mov.q 320, [[COUNT:r[0-9]+]]
// CHECK: mov.b r0, [r{{[0-9]+}}++]
// CHECK-NEXT: dec.q [[COUNT]]
// CHECK-NEXT: testjne.q [[COUNT]], [[COUNT]],
// CHECK: cmp.q 200,
// CHECK-NEXT: jne
// CHECK: ret
  for (u32 y = 0; y < SCREEN_HEIGHT; ++y)
    for (u32 x = 0; x < SCREEN_WIDTH; ++x)
      *(volatile u8 *)(FB_BASE + (u64)y * SCREEN_WIDTH + x) = (u8)color;
}
