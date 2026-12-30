# REQUIRES: bedrock
# RUN: rm -rf %t && split-file %s %t && cd %t
# RUN: llvm-mc -triple=bedrock -filetype=obj a.s -o a.o
# RUN: llvm-mc -triple=bedrock -filetype=obj b.s -o b.o
# RUN: ld.lld -shared b.o -soname=b.so -o b.so
# RUN: ld.lld a.o -e 0 -Ttext=0x20000 --section-start=.data=0x30000 -o a
# RUN: llvm-readelf -lsW a | FileCheck %s --check-prefix=LAYOUT
# RUN: llvm-readobj -x .data -x .debug_info a | FileCheck %s
# RUN: ld.lld -pie a.o -e 0 -Ttext=0x20000 --section-start=.data=0x30000 -o a.pie
# RUN: llvm-readobj -r a.pie | FileCheck %s --check-prefix=NORELOC

## The image base is the lowest address of a PT_LOAD, and __executable_start.
# LAYOUT: LOAD 0x000000 0x0000000000010000
# LAYOUT: 0000000000010000 0 NOTYPE LOCAL HIDDEN {{.*}} __executable_start

## The sizes 5 and 5 + 1, the offsets 4 and 4 + 4 of t2 in the TLS segment, and
## the distances from the image base to the symbol v at 0x30000.
# CHECK:      Hex dump of section '.data':
# CHECK-NEXT: 0x00030000 05000000 06000000 00000000 04000000
# CHECK-NEXT: 0x00030010 08000000 00000000 00000200 01000200
# CHECK-NEXT: 0x00030020 00000000 dcfffeff
# CHECK:      Hex dump of section '.debug_info':
# CHECK-NEXT: 0x00000000 04000000 00000000

# NORELOC:      Relocations [
# NORELOC-NEXT: ]

## A linker script can leave the ELF header out of every PT_LOAD.
# RUN: llvm-mc -triple=bedrock -filetype=obj e.s -o e.o
# RUN: ld.lld -T e.ld e.o -o e
# RUN: llvm-readobj -x .data e | FileCheck %s --check-prefix=SCRIPT
# RUN: ld.lld -T e.ld --oformat=binary e.o -o e.bin
# RUN: od -An -tx1 -j4096 e.bin | FileCheck %s --check-prefix=BINARY
# SCRIPT: 0x40001000 00100000 00000040 00000000
# BINARY: 00 10 00 00 00 00 00 40 00 00 00 00

## An image has the offset only of its own symbol.
# RUN: llvm-mc -triple=bedrock -filetype=obj c.s -o c.o
# RUN: not ld.lld c.o b.so -e 0 -o /dev/null 2>&1 | FileCheck %s --check-prefix=ERR
# ERR: error: {{.*}}relocation R_BEDROCK_TLS_MODULE_OFFSET64 needs a definition of 'shared' in this image

## A field that does not hold the result is an error.
# RUN: llvm-mc -triple=bedrock -filetype=obj d.s -o d.o
# RUN: not ld.lld d.o -e 0 -o /dev/null 2>&1 | FileCheck %s --check-prefix=RANGE
# RANGE: error: {{.*}}relocation R_BEDROCK_SIZE32 out of range

#--- a.s
.text
.reloc ., R_BEDROCK_NONE, __executable_start
f:
ret
.section .tdata,"awT",@progbits
.long 1
.globl t2
.type t2,@object
t2:
.long 2
.data
v:
.long v@size32
.quad v@size64+1
.long t2@tls_module_offset32
.quad t2@tls_module_offset64+4
.long v@image_rel32s
.quad v@image_rel64+1
.long f@pltpcrel32s
.size v, 5
.section .debug_info,"",@progbits
.quad t2@tls_module_offset64

#--- b.s
.section .tdata,"awT",@progbits
.globl shared
.type shared,@object
shared:
.long 2
.size shared, 4

#--- c.s
.section .debug_info,"",@progbits
.quad shared@tls_module_offset64

#--- d.s
.data
.globl huge
huge:
.long huge@size32
.size huge, 0x100000000

#--- e.s
.globl _start
_start:
ret
.data
v:
.long v@image_rel32s
.quad __executable_start

#--- e.ld
SECTIONS {
  . = 0x40000000;
  .text : { *(.text) }
  . = ALIGN(4096);
  .data : { *(.data) }
}
