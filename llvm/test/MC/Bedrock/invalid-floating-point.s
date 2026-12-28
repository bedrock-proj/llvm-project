; REQUIRES: bedrock-registered-target
; RUN: not llvm-mc -triple=bedrock %s -o /dev/null 2>&1 | FileCheck %s

; CHECK: :[[#@LINE+1]]:{{[0-9]+}}: error:
fadd.s 1.0!d, f1
; CHECK: :[[#@LINE+1]]:{{[0-9]+}}: error:
fadd.d 0x10000!h, f1
; CHECK: :[[#@LINE+1]]:{{[0-9]+}}: error:
fadd.s 0x100000000, f1
; CHECK: :[[#@LINE+1]]:{{[0-9]+}}: error:
fadd.d 1.0!w, f1
; CHECK: :[[#@LINE+1]]:{{[0-9]+}}: error:
fadd.d 1.0, r1
; CHECK: :[[#@LINE+1]]:{{[0-9]+}}: error:
fpushp pair4
; The encoding of two 8-byte payloads is too long.
; CHECK: :[[#@LINE+1]]:{{[0-9]+}}: error:
fbndii.d 0.1, f1, 0.2
