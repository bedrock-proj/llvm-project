// RUN: not llvm-mc -triple=bedrock %s 2>&1 | FileCheck %s

jmp 3!Q
// CHECK: :[[#@LINE-1]]:5: error: invalid operand for instruction
trace 5!L
// CHECK: :[[#@LINE-1]]:7: error: invalid operand for instruction
add.q 300!B, r1
// CHECK: :[[#@LINE-1]]:7: error: invalid operand for instruction
mov.q [r0 + 300!B], r1
// CHECK: :[[#@LINE-1]]:7: error: no addressing mode has these parts
jmp 3!
// CHECK: :[[#@LINE-1]]:7: error: expected the size of a payload
mov.l [ds:r0 + r1 * 8], r2
// CHECK: :[[#@LINE-1]]:7: error: invalid operand for instruction
mov.l [ds:r0 + r1 + 16], r2
// CHECK: :[[#@LINE-1]]:19: error: expected '*' and the scale of the index
