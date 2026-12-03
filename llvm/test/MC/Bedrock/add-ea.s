# RUN: llvm-mc --triple=bedrock -show-encoding %s | FileCheck %s

# ADD.{B|W|L|Q} Rn, <ea>: MEDIUM framing 11 and the length field, then
# 00001 zz ssss eeeeeee. A GPR selector 000rrrr selects [Rn] without a payload.
# CHECK: ADD.L R1, [R2] ; encoding: [0xc0,0x30,0x82]
ADD.L R1, [R2]

# A GPRDISP selector 1rrrrdd selects [Rn + disp] with an 8-bit displacement at
# dd 00, one byte longer: the length field holds 1.
# CHECK: ADD.L R1, [R2 + 16] ; encoding: [0xc4,0x30,0xc8,0x10]
add.l r1, [r2 + 16]
