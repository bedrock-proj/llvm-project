; REQUIRES: bedrock-registered-target
; RUN: not llvm-mc -triple=bedrock %s -o /dev/null 2>&1 | FileCheck %s

; There is no H format.
; CHECK: :[[#@LINE+1]]:{{[0-9]+}}: error:
fsina.h f1, f2
; The operands are F registers.
; CHECK: :[[#@LINE+1]]:{{[0-9]+}}: error:
fsina.s r1, f2
; CHECK: :[[#@LINE+1]]:{{[0-9]+}}: error:
flog2a.d [r1], f2
; FSINCOSA has two destinations.
; CHECK: :[[#@LINE+1]]:{{[0-9]+}}: error:
fsincosa.s f1, f2
