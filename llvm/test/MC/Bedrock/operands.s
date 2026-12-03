# RUN: llvm-mc --triple=bedrock -mattr=+fp,+vector -show-encoding %s \
# RUN:   | FileCheck %s

# Each expected encoding comes from the form's bit pattern after its framing
# 11 and the length field L (the encoded length minus 3). Payloads follow in
# payload order, little-endian; an EA descriptor follows in bit order.

# A memory order is a /name suffix after the size suffix.
# CMPXCHG.{B|W|L|Q}/order Rn, Rn, <ea>: EXTRALONG 11111100010100 zz ooo xxxx
# dddd eeeeeee, with ACQUIRE = 1 and the EA [R3] = 0000011.
# CHECK: CMPXCHG.Q/ACQUIRE R1, R2, [R3] ; encoding: [0xcb,0xf1,0x4c,0x89,0x03]
CMPXCHG.Q/ACQUIRE R1, R2, [R3]
# FETCHADD.{B|W|L|Q}/order Rn, <ea>: 11111100010010 zz 0000 ooo ssss eeeeeee,
# with SEQCST = 4.
# CHECK: FETCHADD.L/SEQCST R1, [R2] ; encoding: [0xcb,0xf1,0x28,0x20,0x82]
fetchadd.l/seqcst r1, [r2]

# SUB.Q imm8, SP takes 1 through 255: SHORT 100101 iiiiiiii.
# CHECK: SUB.Q 5, SP ; encoding: [0xa5,0x05]
SUB.Q 5, SP
# 0 is not one of them, so the line takes MEDIUM <imm16s>, SP:
# 111011110000001000 and the 16-bit payload.
# CHECK: SUB.Q 0, SP ; encoding: [0xcb,0xbc,0x08,0x00,0x00]
SUB.Q 0, SP

# PTQUERY pt_level, Rn, Rn: 111101100111000 iii ssss dddd.
# CHECK: PTQUERY 1, R1, R2 ; encoding: [0xc7,0xd9,0xc1,0x12]
PTQUERY 1, R1, R2

# A control register selector and a counter ID are 16-bit payloads.
# RDCR <imm16>, Rn: 11101101000001 dddd.
# CHECK: RDCR 16, R1 ; encoding: [0xcb,0xb4,0x11,0x10,0x00]
RDCR 0x10, R1
# WRCR Rn, <imm16>: 11101101010001 ssss.
# CHECK: WRCR R2, 16 ; encoding: [0xcb,0xb5,0x12,0x10,0x00]
WRCR R2, 0x10
# RDPMC <imm16>, Rn: 11101101000101 dddd.
# CHECK: RDPMC 2, R3 ; encoding: [0xcb,0xb4,0x53,0x02,0x00]
RDPMC 2, R3

# FMOVCR.{S|D} <fconst_id>, Fn: 11101100100 z 00 dddd and the 8-bit ID.
# CHECK: FMOVCR.S 1, F1 ; encoding: [0xc7,0xb2,0x01,0x01]
FMOVCR.S 1, F1

# An address is its parts in brackets.
# VGATHER.{B|W|L|Q} Pn, Pn, [Rn + Vn * scale], Vn:
# 111111100000010011 zz bbbb pppp cccc vvvvv xxxxx.
# CHECK: VGATHER.B P1, P2, [R1 + V3 * 1], V4 ; encoding: [0xcf,0xf8,0x13,0x04,0x48,0x83]
VGATHER.B P1, P2, [R1 + V3 * 1], V4
# The same with an 8-bit displacement: 111111100000010100 zz ...
# CHECK: VGATHER.L P1, P2, [R1 + V3 * 4 + -8], V4 ; encoding: [0xd3,0xf8,0x14,0x84,0x48,0x83,0xf8]
VGATHER.L P1, P2, [R1 + V3 * 4 + -8], V4
# VGATHER.{B|W|L|Q} Pn, Pn, [Rn + Rn], Vn: 111111100000010000 zz 0 bbbb pppp
# cccc ssss vvvvv.
# CHECK: VGATHER.W P1, P2, [R1 + R5], V4 ; encoding: [0xcf,0xf8,0x10,0x42,0x24,0xa4]
VGATHER.W P1, P2, [R1 + R5], V4
# VGATHER.Q Pn, Pn, [Vn], Vn: 111111100000010001000001 pppp cccc vvvvv xxxxx.
# CHECK: VGATHER.Q P1, P2, [V3], V4 ; encoding: [0xcf,0xf8,0x11,0x04,0x48,0x83]
VGATHER.Q P1, P2, [V3], V4
# VSCATTER.{B|W|L|Q} Pn, Pn, Vn, [Rn + Vn * scale]: 111111100000011011 zz ...
# CHECK: VSCATTER.B P1, P2, V4, [R1 + V3 * 1] ; encoding: [0xcf,0xf8,0x1b,0x04,0x48,0x83]
VSCATTER.B P1, P2, V4, [R1 + V3 * 1]

# PMOV's EA has the width of a predicate register, which the implementation
# gives, so the scale is the name of its group (U-285).
# PMOV <ea>, Pn: 1111111000000011000000000000000 pppp eeeeeee, the escape
# 0111000, and the SEGIDX descriptor 1 sss 0010 bbbb iiii with DS = 0, then
# the 8-bit displacement.
# CHECK: PMOV [DS:R1 + R2 * PREDICATE + 16], P3 ; encoding: [0xdb,0xf8,0x0c,0x00,0x01,0xb8,0x82,0x12,0x10]
PMOV [DS:R1 + R2 * predicate + 16], P3

# A D value that an S payload converts to without rounding takes the 32-bit
# payload, the shortest encoding, whether it is written as a constant or as !
# and its encoding.
# CHECK: FADD.D -0x1.579bdep-108, F1 ; encoding: [0xd7,0xe4,0x90,0x9e,0xef,0xcd,0xab,0x89]
FADD.D -0x1.579bdep-108, F1
# CHECK: FADD.D -0x1.579bdep-108, F1 ; encoding: [0xd7,0xe4,0x90,0x9e,0xef,0xcd,0xab,0x89]
FADD.D !0xb93579bde0000000, F1
# A NaN of the D format takes the 64-bit payload: the conversion of an S NaN
# depends on FSTATUS.DN.
# CHECK: FADD.D !0x7fffffffe0000000, F1 ; encoding: [0xe7,0xe4,0x90,0x9f,0x00,0x00,0x00,0xe0,0xff,0xff,0xff,0x7f]
FADD.D !0x7fffffffe0000000, F1
# ! and the name of a format give the payload of that format, in any case
# (U-284).
# CHECK: FADD.D !S0x7fffffff, F1 ; encoding: [0xd7,0xe4,0x90,0x9e,0xff,0xff,0xff,0x7f]
FADD.D !S0x7FFFFFFF, F1
# CHECK: FADD.D !S0x7fffffff, F1 ; encoding: [0xd7,0xe4,0x90,0x9e,0xff,0xff,0xff,0x7f]
FADD.D !s0x7fffffff, F1
# CHECK: FADD.S !D0x123456789abcdef, F1 ; encoding: [0xe7,0xe4,0x10,0x9f,0xef,0xcd,0xab,0x89,0x67,0x45,0x23,0x01]
FADD.S !D0x0123456789ABCDEF, F1
# A D value that no S value converts to takes the 64-bit payload.
# CHECK: FADD.D 0x1.999999999999ap-4, F1 ; encoding: [0xe7,0xe4,0x90,0x9f,0x9a,0x99,0x99,0x99,0x99,0x99,0xb9,0x3f]
FADD.D 0.1, F1
