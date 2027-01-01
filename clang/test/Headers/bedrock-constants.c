// REQUIRES: bedrock-registered-target
// RUN: %clang_cc1 -triple bedrock -std=c11 -ffreestanding -internal-isystem %S/../../lib/Headers -fsyntax-only -verify %s
// RUN: %clang_cc1 -triple bedrock -ffreestanding -internal-isystem %S/../../lib/Headers -E -x assembler-with-cpp -D__ASSEMBLER__ %s | FileCheck %s

// The header has only constants, and assembly can include it.

// expected-no-diagnostics

#include <bedrockconstants.h>

#ifdef __ASSEMBLER__
// CHECK: wrcr r1, 0x010E
wrcr r1, __BEDROCK_CR_UCTL
// CHECK: mov 0x100000000, r1
mov __BEDROCK_UCTL_V, r1
// CHECK: mov.q [sp + 16], r2
mov.q [sp + __BEDROCK_EVENT_FRAME_SAVED_PC_OFFSET], r2
#else
_Static_assert(__BEDROCK_STATUS_IE == 1 << 5, "");
// The complement of a field has all the other bits of a 64-bit value.
_Static_assert(~__BEDROCK_ASCR_ASID_MASK == 0xFFFFFFFF0000FFFF, "");
_Static_assert((0xFFFF & __BEDROCK_PTE_LEAF_AM_MASK) ==
                   __BEDROCK_PTE_LEAF_AM_MMIO_RW,
               "");
_Static_assert(__BEDROCK_EVENT_PAGE_NOT_PRESENT == 0x20, "");
_Static_assert(__BEDROCK_CPUID_EXTENSION_DIRECTORY_FEATURES == 0x100000001, "");
#endif
