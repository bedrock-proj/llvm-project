# REQUIRES: bedrock
## The TLS block of an executable is at the size of the thread control block, 16 bytes,
## rounded up to the alignment of PT_TLS.
# RUN: rm -rf %t && mkdir -p %t
# RUN: llvm-mc -triple=bedrock -filetype=obj --defsym ALIGN=4 %s -o %t/a4.o
# RUN: ld.lld %t/a4.o -o %t/a4
# RUN: llvm-objdump -s -j .data %t/a4 | FileCheck %s --check-prefix=A4
# RUN: llvm-mc -triple=bedrock -filetype=obj --defsym ALIGN=64 %s -o %t/a64.o
# RUN: ld.lld %t/a64.o -o %t/a64
# RUN: llvm-objdump -s -j .data %t/a64 | FileCheck %s --check-prefix=A64

# A4:  10000000 00000000 18000000 00000000
# A64: 40000000 00000000 48000000 00000000

.globl _start
_start:
  ret

.data
  .reloc ., R_BEDROCK_TLS_OFFSET64, first
  .quad 0
  .reloc ., R_BEDROCK_TLS_OFFSET64, second
  .quad 0

.section .tdata,"awT",@progbits
.balign ALIGN
.type first,@tls_object
first:
  .quad 1
.type second,@tls_object
second:
  .quad 2
