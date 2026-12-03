# RUN: not llvm-mc --triple=bedrock -mattr=+fp,+vector,+bf -show-encoding \
# RUN:   %s 2>&1 | FileCheck %s

# No form takes the value: FMOVCR's table has no constant 255.
# CHECK: [[@LINE+1]]:10: error: the value does not fit the immediate
FMOVCR.S 255, F1

# PTQUERY's pt_level takes 1 through 4.
# CHECK: [[@LINE+1]]:9: error: the value does not fit the immediate
PTQUERY 7, R1, R2

# A memory order that the table does not name.
# CHECK: [[@LINE+1]]:1: error: unknown mnemonic
CMPXCHG.Q/BOGUS R1, R2, [R3]

# A mnemonic with its suffixes has no space.
# CHECK: [[@LINE+1]]:11: error: a mnemonic with its suffixes does not contain a space
CMPXCHG.Q /ACQUIRE R1, R2, [R3]

# The scale of PMOV's EA is the name of the predicate group, not a number.
# CHECK: [[@LINE+1]]:6: error: no EA form of the operand encodes this address
PMOV [DS:R1 + R2 * 8 + 16], P3

# The name of a group is the scale only where the implementation gives the
# width.
# CHECK: [[@LINE+1]]:10: error: no EA form of the operand encodes this address
ADD.L 5, [DS:R1 + R2 * PREDICATE + 16]

# A vector register is an index only in the address of VGATHER and VSCATTER.
# CHECK: [[@LINE+1]]:11: error: no EA form of the operand encodes this address
ADD.L R1, [DS:R1 + V3 * 4 + 16]

# Two operands that must differ name the same register.
# CHECK: [[@LINE+1]]:1: error: two operands that must differ name the same register
DIVMODU.L R1, R2, R2

# The two immediates add to the bits of the operation size or more.
# CHECK: [[@LINE+1]]:1: error: the two immediates add to 32 or more, the bits of the operation size
BFEXTS.L 16, 16, R1, R2

# No FEA immediate form has an H payload.
# CHECK: [[@LINE+1]]:8: error: no EA form of the operand encodes this address
FADD.D !H0x7C01, F1

# The encoding does not fit the named format.
# CHECK: [[@LINE+1]]:8: error: no EA form of the operand encodes this address
FADD.D !S0x1FFFFFFFF, F1

# ! and a letter that names no format.
# CHECK: [[@LINE+1]]:9: error: expected the name of a format and an integer literal after '!'
FADD.D !X0x1, F1
