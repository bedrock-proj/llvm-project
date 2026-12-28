// RUN: llvm-mc -triple=bedrock -show-encoding %s | FileCheck %s
// RUN: llvm-mc -triple=bedrock %s | llvm-mc -triple=bedrock -filetype=obj -o %t.o
// RUN: llvm-objdump -d %t.o | FileCheck %s --check-prefix=DISASM

// ! and a size after a payload operand give the size of the payload. The
// disassembler writes it if a shorter payload takes the value.

jmp 3!L
// CHECK: jmp	3!l {{.*}} encoding: [0xd3,0x8d,0x11,0x03,0x00,0x00,0x00]
// DISASM: jmp	3!l
jeq 5!w
// CHECK: jeq	5 {{.*}} encoding: [0xcb,0x95,0x02,0x05,0x00]
// DISASM: jeq	5{{$}}
add.q 1!L, r3
// CHECK: add.q	1!l, r3 {{.*}} encoding: [0xd1,0xb8,0x63,0x01,0x00,0x00,0x00]
// DISASM: add.q	1!l, r3
cmp.q 5!W, [r1 + 7!L]
// CHECK: cmp.q	5!w, [r1 + 7!l] {{.*}} encoding: [0xd9,0x3a,0xc6,0x07,0x00,0x00,0x00,0x05,0x00]
// DISASM: cmp.q	5!w, [r1 + 7!l]
cmpjugt.b 5!W, r1, 4!W
// CHECK: cmpjugt.b	5!w, r1, 4!w {{.*}} encoding: [0xd3,0xa1,0xb1,0x05,0x00,0x04,0x00]
// DISASM: cmpjugt.b	5!w, r1, 4!w
mov.q [r0 - 8!W], r1
// CHECK: mov.q	[r0 - 8!w], r1 {{.*}} encoding: [0xc8,0x98,0xc1,0xf8,0xff]
// DISASM: mov.q	[r0 - 8!w], r1
mov.l [ds:r0 + r1++ * 4 + 16!L], r2
// CHECK: mov.l	[ds:r0 + r1++ * 4 + 16!l], r2 {{.*}} encoding: [0xd8,0x91,0x3a,0x80,0x01,0x10,0x00,0x00,0x00]
// DISASM: mov.l	[ds:r0 + r1++ * 4 + 16!l], r2
rep r2, mov.b [r1 + 2!W], [r3++]
// CHECK: rep	r2, mov.b	[r1 + 2!w], [r3++]
// DISASM: rep	r2, mov.b	[r1 + 2!w], [r3++]

// A symbol keeps the size, also when its distance is known.
jmp near!L
// CHECK: jmp	near!l {{.*}} encoding: [0xd3,0x8d,0x11,A,A,A,A]
// DISASM: d3 8d 11 {{.*}} jmp	0!l
near:
jmp near!W
// CHECK: jmp	near!w {{.*}} encoding: [0xcb,0x85,0x11,A,A]
// DISASM: cb 85 11 {{.*}} jmp
add.l near!W, r3
// CHECK: add.l	near!w, r3 {{.*}} encoding: [0xc9,0xb0,0x53,A,A]
