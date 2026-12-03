# RUN: not llvm-mc --triple=bedrock -mattr=+fp -show-encoding %s 2>&1 \
# RUN:   | FileCheck %s

# A value that no width of the form holds at the operation width.
# CHECK: [[@LINE+1]]:7: error: the value does not fit the immediate
ADD.B 300, [R1]

# A scale other than the width of the operand in bytes.
# CHECK: [[@LINE+1]]:10: error: no EA form of the operand encodes this address
ADD.L 5, [DS:R1 + R2 * 8 + 16]

# CS has no encoding, so no segment field selects it.
# CHECK: [[@LINE+1]]:10: error: no EA form of the operand encodes this address
ADD.L 5, [CS:R1 + R2 * 4 + 16]

# A body that the Repeat field of the instruction does not allow.
# CHECK: [[@LINE+1]]:11: error: the Repeat field of the body does not allow it here
REPNE R3, (JNE 0)

# An integer where the operand takes a floating-point value.
# CHECK: [[@LINE+1]]:8: error: no EA form of the operand encodes this address
FADD.S 5, F2

# A form that needs a CPUID feature that the subtarget lacks.
# CHECK: [[@LINE+1]]:1: error: the instruction requires: LDSTP
LDP [SP + 32], PAIR3

# A length that the length field cannot give.
# CHECK: [[@LINE+1]]:5: error: no value of the length field gives the length
LEN 18, ADD.Q 8, SP
