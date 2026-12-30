; REQUIRES: bedrock-registered-target
; RUN: not llvm-mc -triple=bedrock %s -o /dev/null 2>&1 | FileCheck %s

; CHECK: :[[#@LINE+1]]:{{[0-9]+}}: error:
wait.l r1, r2
; CHECK: :[[#@LINE+1]]:{{[0-9]+}}: error:
wait.l [r1], [r2]
; CHECK: :[[#@LINE+1]]:{{[0-9]+}}: error:
wait.l 5, [r2]
; CHECK: :[[#@LINE+1]]:{{[0-9]+}}: error:
wake r2
; CHECK: :[[#@LINE+1]]:{{[0-9]+}}: error:
wake.l [r2]
