# RUN: llvm-mc --triple=bedrock -mattr=+fp,+vector,+ldstp -show-encoding %s \
# RUN:   | FileCheck %s

# Each expected encoding comes from the form's bit pattern after its framing:
# 0 (EXTRASHORT), 10 (SHORT), or 11 and the length field L (the encoded length
# minus 3) for the extended opcode spaces. Payloads follow in payload order.

# ADD.Q 8, SP: EXTRASHORT 0001110.
# CHECK: ADD.Q 8, SP ; encoding: [0x0e]
ADD.Q 8, SP

# ADD.{L|Q} Rn, Rn: SHORT 00001 z ssss dddd.
# CHECK: ADD.L R1, R2 ; encoding: [0x82,0x12]
ADD.L R1, R2
# CHECK: ADD.Q R1, R2 ; encoding: [0x83,0x12]
add.q r1, r2

# ADD.Q imm8, SP: SHORT 100011 iiiiiiii.
# CHECK: ADD.Q 200, SP ; encoding: [0xa3,0xc8]
ADD.Q 200, SP

# ADD.Q <imm16s>, SP: MEDIUM 111011110000000000, L = 2, then 300 in 16 bits.
# CHECK: ADD.Q 300, SP ; encoding: [0xcb,0xbc,0x00,0x2c,0x01]
ADD.Q 300, SP

# ADD.{B|W|L|Q} Rn, <ea>: MEDIUM 00001 zz ssss eeeeeee; GPR is 000rrrr, GPRDISP
# with an 8-bit displacement 1rrrr00.
# CHECK: ADD.L R1, [R2] ; encoding: [0xc0,0x30,0x82]
ADD.L R1, [R2]
# CHECK: ADD.L R1, [R2 + 16] ; encoding: [0xc4,0x30,0xc8,0x10]
ADD.L R1, [R2 + 16]

# ADD.{B|W|L|Q} <ea>, Rn: MEDIUM 01001 zz dddd eeeeeee.
# CHECK: ADD.L [R2], R1 ; encoding: [0xc1,0x30,0x82]
ADD.L [R2], R1

# ADD.{B|W|L|Q} <imm8s>, <ea>: MEDIUM 11100 zz 0001 eeeeeee, then the immediate.
# CHECK: ADD.B -1, [R1] ; encoding: [0xc7,0x80,0x81,0xff]
ADD.B -1, [R1]

# ADD.{W|L|Q} <imm16s>, <ea>: MEDIUM 11100 zz 0010 eeeeeee.
# CHECK: ADD.W 1000, [R1] ; encoding: [0xcb,0x89,0x01,0xe8,0x03]
ADD.W 1000, [R1]
# ADD.{L|Q} <imm32s>, <ea>: MEDIUM 111001 z 0011 eeeeeee.
# CHECK: ADD.L 100000, [R1] ; encoding: [0xd3,0x91,0x81,0xa0,0x86,0x01,0x00]
ADD.L 100000, [R1]
# ADD.Q <imm64>, <ea>: MEDIUM 11101000000 eeeeeee.
# CHECK: ADD.Q 4294967296, [R1] ; encoding: [0xe3,0xa0,0x01,0x00,0x00,0x00,0x00,0x01,0x00,0x00,0x00]
ADD.Q 0x100000000, [R1]

# The shortest width that keeps the value at the operation width: 255 at Q
# needs imm16s.
# CHECK: ADD.Q 255, [R1] ; encoding: [0xcb,0x99,0x01,0xff,0x00]
ADD.Q 255, [R1]

# A length request picks a form with a length field and pads with zeros:
# MEDIUM <imm16s>, SP with L = 5.
# CHECK: LEN 8, ADD.Q 8, SP ; encoding: [0xd7,0xbc,0x00,0x08,0x00,0x00,0x00,0x00]
LEN 8, ADD.Q 8, SP

# Jcc imm8s: SHORT 11 cccc iiiiiiii, a displacement from the instruction.
# CHECK: JNE loop ; encoding: [0xb3,A]
# CHECK-NEXT: fixup A - offset: 1, value: loop+1, kind: FK_PCRel_1
loop:
JNE loop
# The other names of a condition spell the same mnemonic.
# CHECK: JEQ loop ; encoding: [0xb2,A]
JZ loop
# Jcc.{L|Q} <ea>: LONG 11110110001001 z cccc eeeeeee.
# CHECK: JEQ.L [R1] ; encoding: [0xc7,0xd8,0x91,0x01]
JEQ.L [R1]

# REPcc Rn, (<instruction>): MEDIUM 1110111110 cccc rrrr, then the body.
# BASEPOSTINC through the 1-byte EXT escape 0110100: descriptor 1 bbbb 100.
# CHECK: REPNE R3, (ADD.B R4, [R1++]) ; encoding: [0xc3,0xbe,0x33,0xc4,0x22,0x34,0x8c]
REPNE R3, (ADD.B R4, [R1++])
# REP is REPcc with condition T.
# CHECK: REPT R3, (ADD.Q R1, [R2]) ; encoding: [0xc3,0xbe,0x03,0xc0,0x38,0x82]
REP R3, (ADD.Q R1, [R2])

# LDP <ea>, PAIRn: EXTRALONG 111111000101010111000000 ddd eeeeeee; SPDISP with
# an 8-bit displacement 0010000.
# CHECK: LDP [SP + 32], PAIR3 ; encoding: [0xcf,0xf1,0x57,0x01,0x90,0x20]
LDP [SP + 32], PAIR3

# FADD.{S|D} Fn, Fn: MEDIUM 101000 z 010 ssss dddd.
# CHECK: FADD.S F1, F2 ; encoding: [0xc2,0x82,0x12]
FADD.S F1, F2
# FADD.{S|D} <ea>, Fn: LONG 1111100100 z 0010 dddd eeeeeee; the 32-bit FEA
# immediate 0011110 holds 0.1 rounded to nearest, ties to even.
# CHECK: FADD.S 0x1.99999ap-4, F2 ; encoding: [0xd7,0xe4,0x11,0x1e,0xcd,0xcc,0xcc,0x3d]
FADD.S 0.1, F2
# The 64-bit FEA immediate 0011111 holds 0.1 in the D format, which no S
# value converts to.
# CHECK: FADD.D 0x1.999999999999ap-4, F3 ; encoding: [0xe7,0xe4,0x91,0x9f,0x9a,0x99,0x99,0x99,0x99,0x99,0xb9,0x3f]
FADD.D 0.1, F3
# ! and the encoding.
# CHECK: FADD.S !0x7fc00000, F1 ; encoding: [0xd7,0xe4,0x10,0x9e,0x00,0x00,0xc0,0x7f]
FADD.S !0x7FC00000, F1

# VCLZ.{B|W|L|Q} Pn, Vn: LONG 11111010000010 zz 1 pppp vvvvv.
# CHECK: VCLZ.B P1, V2 ; encoding: [0xc7,0xe8,0x22,0x22]
VCLZ.B P1, V2
# VCLZ.{B|W|L|Q} Pn, <ea>, Vn: XXLONG 11111110000000100011 zz 0111 pppp vvvvv
# eeeeeee.
# CHECK: VCLZ.W P1, [R1 + 16], V3 ; encoding: [0xd3,0xf8,0x08,0xd7,0x11,0xc4,0x10]
VCLZ.W P1, [R1 + 16], V3
