; REQUIRES: bedrock-registered-target
; RUN: not llvm-mc -triple=bedrock %s 2>&1 | FileCheck %s

rdpmc ptcr, r2
; CHECK: :[[#@LINE-1]]:7: error: invalid operand for instruction

rdcr cycle, r2
; CHECK: :[[#@LINE-1]]:6: error: expected a control register
