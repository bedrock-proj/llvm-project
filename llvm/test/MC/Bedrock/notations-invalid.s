; REQUIRES: bedrock-registered-target
; RUN: split-file %s %t
; RUN: not llvm-mc -triple=bedrock %t/names.s 2>&1 | FileCheck %t/names.s
; RUN: not llvm-mc -triple=bedrock -filetype=obj %t/places.s -o /dev/null 2>&1 \
; RUN:   | FileCheck %t/places.s

;--- names.s
;; A relocation of the loader or of a relaxation has no notation.
; CHECK: [[#@LINE+1]]:{{.*}} error: {{.*}}invalid
.quad x@glob_dat
; CHECK: [[#@LINE+1]]:{{.*}} error: {{.*}}invalid
.quad x@add64
; CHECK: [[#@LINE+1]]:{{.*}} error: {{.*}}invalid
.long x@pcrel32

;--- places.s
; CHECK: [[#@LINE+1]]:{{.*}} error: @abs64 cannot write this field
mov x@abs64, r1
; CHECK: [[#@LINE+1]]:{{.*}} error: @gotpcrel32s cannot write this field
mov.q [r1 + x@gotpcrel32s], r2
; CHECK: [[#@LINE+1]]:{{.*}} error: @tls_offset32s cannot write this field
mov.q [r1 + x@tls_offset32s], r2
; CHECK: [[#@LINE+1]]:{{.*}} error: @gotpcrel32s cannot write this field
mov.q [pc + r1 * 8 + x@gotpcrel32s], r2
; CHECK: [[#@LINE+1]]:{{.*}} error: @disp32s cannot write this field
mov.q [pc + r1 * 8 + x@disp32s], r2
; CHECK: [[#@LINE+1]]:{{.*}} error: @call32s cannot write this field
jmp x@call32s
; CHECK: [[#@LINE+1]]:{{.*}} error: @plt32s cannot write this field
jeq x@plt32s
.data
; CHECK: [[#@LINE+1]]:{{.*}} error: @pcrel64 cannot write this field
.long x@pcrel64
; CHECK: [[#@LINE+1]]:{{.*}} error: @plt32s cannot write this field
.long x@plt32s
; CHECK: [[#@LINE+1]]:{{.*}} error: a difference cannot have a notation
.long x@pltpcrel32s - .
