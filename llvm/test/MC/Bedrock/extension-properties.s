; An object states the extensions whose instructions it holds, and needs those
; that its options allow.
; RUN: split-file %s %t
; RUN: llvm-mc -filetype=obj -triple=bedrock %t/uses.s -o %t/plain.o
; RUN: llvm-readelf -n %t/plain.o | FileCheck %s --check-prefix=PLAIN
; RUN: llvm-mc -filetype=obj -triple=bedrock -mattr=+vectorfp,+wait %t/uses.s -o %t/on.o
; RUN: llvm-readelf -n %t/on.o | FileCheck %s --check-prefix=ON
; RUN: llvm-mc -filetype=obj -triple=bedrock -mattr=+vector %t/base.s -o %t/base.o
; RUN: llvm-readelf -n %t/base.o | FileCheck %s --check-prefix=BASE
; RUN: llvm-mc -filetype=obj -triple=bedrock %t/given.s -o %t/given.o
; RUN: llvm-readelf -n %t/given.o | FileCheck %s --check-prefix=GIVEN

; PLAIN:      Properties: Bedrock ISA needed: FP
; PLAIN-NEXT: Bedrock ISA used: FP, VECTOR, VECTORFP, WAIT{{$}}

; ON:      Properties: Bedrock ISA needed: FP, VECTOR, VECTORFP, WAIT{{$}}
; ON-NEXT: Bedrock ISA used: FP, VECTOR, VECTORFP, WAIT{{$}}

; BASE-NOT: needed
; BASE:     Properties: Bedrock ISA used: <None>

; GIVEN-NOT: Bedrock ISA
; GIVEN:     Properties: Bedrock continuation: protected
; GIVEN-NOT: Bedrock ISA

;--- uses.s
rep r2, fmov.d f1, [r3++]
vadd.l p1, v2, v3
vfadd.s p1, v2, v3
wake [r1]

;--- base.s
nop

;--- given.s
vadd.l p1, v2, v3
.section .note.gnu.property, "a", @note
.p2align 3
.long 4, 16, 5
.asciz "GNU"
.long 0xc0000003, 4, 1, 0
