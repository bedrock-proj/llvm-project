; REQUIRES: bedrock-registered-target
; RUN: not llvm-mc -triple=bedrock %s -o /dev/null 2>&1 | FileCheck %s

; CHECK: :[[#@LINE+1]]:{{[0-9]+}}: error:
plcall r3, f
; CHECK: :[[#@LINE+1]]:{{[0-9]+}}: error:
plcall [r3], r4
; CHECK: :[[#@LINE+1]]:{{[0-9]+}}: error:
pcall.q r4
; CHECK: :[[#@LINE+1]]:{{[0-9]+}}: error:
pret r1
; CHECK: :[[#@LINE+1]]:{{[0-9]+}}: error:
cfissave [r5]
