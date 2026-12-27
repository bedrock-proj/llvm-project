# REQUIRES: bedrock
# RUN: rm -rf %t && split-file %s %t && cd %t
# RUN: llvm-mc -triple=bedrock -filetype=obj a.s -o a.o
# RUN: llvm-mc -triple=bedrock -filetype=obj b.s -o b.o
# RUN: llvm-readobj -r a.o | FileCheck %s --check-prefix=RELOC

## The linker keeps the alignment and removes the other padding.
# RUN: ld.lld -Ttext=0x10000 a.o b.o -o relaxed
# RUN: llvm-objdump -d --no-show-raw-insn relaxed | FileCheck %s --check-prefix=RELAX

## It removes the padding also when it shortens no call.
# RUN: ld.lld --no-relax --emit-relocs -Ttext=0x10000 a.o b.o -o long
# RUN: llvm-objdump -dr --no-show-raw-insn long | FileCheck %s --check-prefix=NORELAX

## An aligned section behind a mark gets a padding with R_BEDROCK_ALIGN. The
## second link has the result of a link in one step.
# RUN: ld.lld -r a.o b.o -o r.o
# RUN: llvm-readobj -r r.o | FileCheck %s --check-prefix=RELOCATABLE
# RUN: ld.lld -Ttext=0x10000 r.o -o two
# RUN: llvm-objdump -d --no-show-raw-insn two | FileCheck %s --check-prefix=RELAX

# RUN: llvm-mc -triple=bedrock -filetype=obj bad.s -o bad.o
# RUN: not ld.lld -Ttext=0x10000 bad.o -o /dev/null 2>&1 | FileCheck %s --check-prefix=ERR
# ERR: error: {{.*}}bad.o:(.text+0x1): R_BEDROCK_ALIGN has 4 bytes of padding for an alignment of 8 bytes and needs 7

## Every alignment of the section has a relocation, also before the first mark.
# RELOC:      Section {{.*}} .rela.text {
# RELOC-NEXT:   0x1 R_BEDROCK_ALIGN - 0x3
# RELOC-NEXT:   0x7 R_BEDROCK_CALL32S target 0x3
# RELOC-NEXT:   0x7 R_BEDROCK_RELAX - 0x0
# RELOC-NEXT:   0xB R_BEDROCK_ALIGN - 0xF
# RELOC-NEXT: }

# RELAX:      10000: ret
# RELAX-NEXT: 10001: nop
# RELAX-NEXT: 10002: nop
# RELAX-NEXT: 10003: nop
# RELAX-EMPTY:
# RELAX-NEXT: <aligned_call>:
# RELAX-NEXT: 10004: call 20
# RELAX-NEXT: 10009: nop
# RELAX:      1000f: nop
# RELAX-EMPTY:
# RELAX-NEXT: <event_entry>:
# RELAX-NEXT: 10010: ret
# RELAX:      <target>:
# RELAX-NEXT: 10018: ret

# NORELAX:      <aligned_call>:
# NORELAX-NEXT: 10004: call 20!l
# NORELAX-NEXT:   0000000000010007: R_BEDROCK_CALL32S target+0x3
# NORELAX-NEXT:   0000000000010007: R_BEDROCK_RELAX *ABS*
# NORELAX-NEXT: 1000b: nop
# NORELAX-NEXT:   000000000001000b: R_BEDROCK_ALIGN *ABS*+0xf
# NORELAX:      <event_entry>:
# NORELAX-NEXT: 10010: ret
# NORELAX:      <target>:
# NORELAX-NEXT: 10018: ret

# RELOCATABLE:      0xB R_BEDROCK_ALIGN - 0xF
# RELOCATABLE-NEXT: 0x1B R_BEDROCK_ALIGN - 0x7
# RELOCATABLE-NEXT: }

#--- a.s
.globl _start
_start:
  ret
  .p2align 2
.globl aligned_call
aligned_call:
  call target
  .balign 16
.globl event_entry
event_entry:
  ret

#--- b.s
.section .text,"ax",@progbits
.globl target
.p2align 3
target:
  ret

#--- bad.s
.globl _start
_start:
  ret
  .reloc ., R_BEDROCK_ALIGN, 4
  .fill 4, 1, 1
  ret
