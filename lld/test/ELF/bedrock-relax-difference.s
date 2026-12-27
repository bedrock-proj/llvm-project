# REQUIRES: bedrock
## The linker shortens the calls. Each distance over a call follows.
# RUN: llvm-mc -triple=bedrock -filetype=obj %s -o %t.o
# RUN: llvm-readobj -r %t.o | FileCheck %s --check-prefix=RELOC
# RUN: ld.lld -Ttext=0x20000 %t.o -o %t
# RUN: llvm-readelf -x .data -x .debug_other %t | FileCheck %s --check-prefix=RELAX
# RUN: llvm-dwarfdump --eh-frame --debug-line %t | FileCheck %s --check-prefix=DWARF
# RUN: ld.lld --no-relax -Ttext=0x20000 %t.o -o %t.long
# RUN: llvm-readelf -x .data -x .debug_other %t.long | FileCheck %s --check-prefix=NORELAX

# RELOC:      Section {{.*}} .rela.data {
# RELOC-NEXT:   0x0 R_BEDROCK_ADD8 .Lend 0x0
# RELOC-NEXT:   0x0 R_BEDROCK_SUB8 _start 0x0
# RELOC-NEXT:   0x1 R_BEDROCK_ADD16 .Lend 0x0
# RELOC-NEXT:   0x1 R_BEDROCK_SUB16 _start 0x0
# RELOC-NEXT:   0x3 R_BEDROCK_ADD32 .Lend 0x0
# RELOC-NEXT:   0x3 R_BEDROCK_SUB32 _start 0x0
# RELOC-NEXT:   0x7 R_BEDROCK_ADD64 .Lend 0x1
# RELOC-NEXT:   0x7 R_BEDROCK_SUB64 _start 0x0
# RELOC-NEXT:   0xF R_BEDROCK_SET_ULEB128 .Lend 0x0
# RELOC-NEXT:   0xF R_BEDROCK_SUB_ULEB128 _start 0x0
# RELOC-NEXT: }

## Two calls of 7 bytes become 5, and the padding becomes 2.
# RELAX:      section '.data':
# RELAX-NEXT: 0c0c000c 0000000d 00000000 0000000c
# RELAX-NEXT: 02
# RELAX:      section '.debug_other':
# RELAX-NEXT: 0c000000 0c

# NORELAX:      section '.data':
# NORELAX-NEXT: 10100010 00000011 00000000 00000010
# NORELAX-NEXT: 02
# NORELAX:      section '.debug_other':
# NORELAX-NEXT: 10000000 10

# DWARF:      FDE {{.*}} pc=00020000...0002000d
# DWARF:      DW_CFA_def_cfa: SP +8
# DWARF:      DW_CFA_advance_loc: 5 to 0x20005
# DWARF:      DW_CFA_advance_loc: 7 to 0x2000c
# DWARF:      0x0000000000020000 1 {{.*}}
# DWARF-NEXT: 0x0000000000020005 2 {{.*}}
# DWARF-NEXT: 0x000000000002000c 3 {{.*}}
# DWARF-NEXT: 0x000000000002000d 3 {{.*}} end_sequence

.text
.file 1 "a.c"
.globl _start
_start:
  .cfi_startproc
  .cfi_def_cfa sp, 8
  .loc 1 1
  call target
  .cfi_def_cfa_offset 16
  .loc 1 2
  call target
  .p2align 2
.Lend:
  .cfi_def_cfa_offset 8
  .loc 1 3
  ret
  .cfi_endproc

.section .text.target,"ax",@progbits
.globl target
target:
  ret

.data
.byte .Lend - _start
.2byte .Lend - _start
.4byte .Lend - _start
.8byte .Lend - _start + 1
.uleb128 .Lend - _start
## No call is between these.
.byte .Lend2 - .Lend1

.section .text.other,"ax",@progbits
  call target
.Lend1:
  nop
  nop
.Lend2:

.section .debug_other,"",@progbits
.4byte .Lend - _start
.uleb128 .Lend - _start
