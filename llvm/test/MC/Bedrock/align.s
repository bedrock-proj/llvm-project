; REQUIRES: bedrock-registered-target
; RUN: llvm-mc -triple=bedrock -filetype=obj < %s -o %t.o
; RUN: llvm-objdump -d --triple=bedrock %t.o | FileCheck %s

nop
.p2align 2
ret

; CHECK: 0: 01
; CHECK-SAME: nop
; CHECK: 1: 01
; CHECK-SAME: nop
; CHECK: 2: 01
; CHECK-SAME: nop
; CHECK: 3: 01
; CHECK-SAME: nop
; CHECK: 4: 02
; CHECK-SAME: ret

; A jump that the linker shortens leaves the alignment after it to the linker.
; RUN: llvm-readobj -r %t.o | FileCheck %s --check-prefix=RELOC
; RELOC-LABEL: Section ({{.*}}) .rela.text.jump {
; RELOC-NEXT: R_BEDROCK_BRDISP32S other 0x2
; RELOC-NEXT: R_BEDROCK_RELAX - 0x0
; RELOC-NEXT: R_BEDROCK_ALIGN - 0xF
; RELOC-NEXT: }
.section .text.jump,"ax",@progbits
jmp other
.p2align 4
ret
