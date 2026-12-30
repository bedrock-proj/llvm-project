; REQUIRES: bedrock
; The merge rules of the program properties.
; RUN: split-file %s %t
; RUN: llvm-mc -filetype=obj -triple=bedrock %t/a.s -o %t/a.o
; RUN: llvm-mc -filetype=obj -triple=bedrock %t/b.s -o %t/b.o
; RUN: llvm-mc -filetype=obj -triple=bedrock %t/none.s -o %t/none.o
; RUN: llvm-mc -filetype=obj -triple=bedrock %t/form.s -o %t/form.o
; RUN: ld.lld %t/a.o %t/b.o -o %t/ab
; RUN: llvm-readelf -n -l %t/ab | FileCheck %s --check-prefix=AB
; RUN: ld.lld -r %t/a.o %t/b.o -o %t/ab.o
; RUN: llvm-readelf -n %t/ab.o | FileCheck %s --check-prefix=AB-NOTE
; RUN: llvm-objcopy --remove-section=.note.gnu.property %t/none.o
; RUN: ld.lld %t/a.o %t/none.o -o %t/an
; RUN: llvm-readelf -n %t/an | FileCheck %s --check-prefix=AN
; RUN: not ld.lld %t/b.o %t/form.o -o /dev/null 2>&1 | FileCheck %s --check-prefix=FORM

; AB: GNU_PROPERTY
; AB: Properties: Bedrock features: CFI
; AB-NEXT: Bedrock ISA needed: VECTOR, CFI, <unknown flags: 0x100>
; AB-NEXT: Bedrock ISA used: FP, VECTOR, CFI
; AB-NOT: Properties
; AB-NOTE: Properties: Bedrock features: CFI

; No input lacks NEEDED in an OR, but one that lacks another property removes it.
; AN:     Properties: Bedrock ISA needed: VECTOR
; AN-NOT: Bedrock

; FORM: error: {{.*}}form.o: the continuation form differs from that of {{.*}}b.o

;--- a.s
.globl _start
_start: nop
.section .note.gnu.property, "a", @note
.p2align 3
.long 4, 48, 5
.asciz "GNU"
.long 0xc0000000, 4, 3, 0
.long 0xc0000001, 4, 4, 0
.long 0xc0000002, 4, 4, 0
;--- b.s
nop
.section .note.gnu.property, "a", @note
.p2align 3
.long 4, 48, 5
.asciz "GNU"
.long 0xc0000000, 4, 1, 0
.long 0xc0000001, 4, 0x120, 0
.long 0xc0000002, 4, 0x21, 0
;--- none.s
nop
;--- form.s
.globl _start
_start: nop
.section .note.gnu.property, "a", @note
.p2align 3
.long 4, 16, 5
.asciz "GNU"
.long 0xc0000003, 4, 1, 0
