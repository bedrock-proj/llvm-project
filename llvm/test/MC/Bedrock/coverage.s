; REQUIRES: bedrock-registered-target
; RUN: llvm-mc -triple=bedrock -show-encoding < %s \
; RUN:   | FileCheck %s --check-prefixes=CHECK-INST
; RUN: llvm-mc -triple=bedrock -show-encoding < %s \
; RUN:   | sed '/.text/d' | sed 's/.*encoding: //g' \
; RUN:   | llvm-mc -triple=bedrock -disassemble -show-encoding \
; RUN:   | FileCheck %s --check-prefixes=CHECK-INST

pushp PAIR3
// CHECK-INST: pushp	pair3                           ; encoding: [0x13]

popp pair4
// CHECK-INST: popp	pair4                           ; encoding: [0x1c]

setf 10
// CHECK-INST: setf	10                              ; encoding: [0xc7,0xd3,0xb2,0x8a]

calleq r1
// CHECK-INST: calleq	r1                              ; encoding: [0xc7,0xd4,0x34,0x21]

jeq.q r1
// CHECK-INST: jeq.q	r1                              ; encoding: [0xc7,0xd4,0xf8,0x21]

bset r1, r2
// CHECK-INST: bset	r1, r2                          ; encoding: [0xc7,0xd3,0x6c,0x12]

lcall r1, r2
// CHECK-INST: lcall	r1, r2                          ; encoding: [0xc7,0xd3,0x2e,0x12]

seglea.q r1, r2
// CHECK-INST: seglea.q	r1, r2                          ; encoding: [0xc7,0xd3,0xdf,0x12]

movt.q r1, r2
// CHECK-INST: movt.q	r1, r2                          ; encoding: [0xc7,0xd4,0xe0,0x12]

movt.q [r2], r1
// CHECK-INST: movt.q	[r2], r1                        ; encoding: [0xcb,0xf0,0x38,0x80,0x82]

movt.q r1, [r2]
// CHECK-INST: movt.q	r1, [r2]                        ; encoding: [0xcb,0xf0,0x38,0x00,0x82]

movf.q r1, r2
// CHECK-INST: movf.q	r1, r2                          ; encoding: [0xc7,0xd4,0xe1,0x12]

movf 0, r1
// CHECK-INST: movf	0, r1                           ; encoding: [0xcb,0xd4,0x30,0x11,0x00]

movf.q r1, [r2]
// CHECK-INST: movf.q	r1, [r2]                        ; encoding: [0xcb,0xf0,0x38,0x08,0x82]

call -262144
// CHECK-INST: call	-262144                         ; encoding: [0xc7,0xe4,0x00,0x00]

call 262144
// CHECK-INST: call	262144                          ; encoding: [0xcc,0x30,0x00,0x00,0x04,0x00]

len 7, call 1000
// CHECK-INST: call	1000                            ; encoding: [0xd3,0xe0,0x03,0xe8,0x00,0x00,0x00]

call 1000
// CHECK-INST: call	1000                            ; encoding: [0xc7,0xe0,0x03,0xe8]

calleq -200
// CHECK-INST: calleq	-200                            ; encoding: [0xc4,0x22,0x38,0xff]

callz -200
// CHECK-INST: calleq	-200                            ; encoding: [0xc4,0x22,0x38,0xff]

clz.q [r2], r1
// CHECK-INST: clz.q	[r2], r1                        ; encoding: [0xc7,0xc3,0xc0,0x82]

minu.q [r2], r1
// CHECK-INST: minu.q	[r2], r1                        ; encoding: [0xc7,0xc1,0xf8,0x82]

maxs.q r1, [r2]
// CHECK-INST: maxs.q	r1, [r2]                        ; encoding: [0xc7,0xc1,0xc0,0x82]

popcnt.q [r2], r1
// CHECK-INST: popcnt.q	[r2], r1                        ; encoding: [0xc7,0xc2,0xf0,0x82]

mul.q [r2], r1
// CHECK-INST: mul.q	[r2], r1                        ; encoding: [0xc7,0xc2,0xc0,0x82]

divu.q [r2], r1
// CHECK-INST: divu.q	[r2], r1                        ; encoding: [0xc7,0xc2,0xd8,0x82]

bset r1, [r2]
// CHECK-INST: bset	r1, [r2]                        ; encoding: [0xc7,0xc4,0x78,0x82]

djeq.b r1, 100
// CHECK-INST: djeq.b	r1, 100                         ; encoding: [0xcb,0xd4,0x10,0x21,0x64]

djmp.l r1, -1000
// CHECK-INST: djmp.l	r1, -1000                       ; encoding: [0xcf,0xd5,0x90,0x01,0x18,0xfc]

djnz.q r1, 0
// CHECK-INST: djne.q	r1, 0                           ; encoding: [0xcb,0xd4,0xd0,0x31,0x00]

cmpjeq.l r1, r2, 1000
// CHECK-INST: cmpjeq.l	r1, r2, 1000                    ; encoding: [0xca,0xe2,0x12,0xe8,0x03]

testjne.q r3, r4, -200
// CHECK-INST: testjne.q	r3, r4, -200            ; encoding: [0xcb,0x73,0x34,0x38,0xff]

cmpjlt.b r1, r2, 100
// CHECK-INST: cmpjlt.b	r1, r2, 100                     ; encoding: [0xc6,0x8c,0x12,0x64]

testjeq.q r3, r4, -5
// CHECK-INST: testjeq.q	r3, r4, -5              ; encoding: [0xc7,0x32,0x34,0xfb]

// A test if one register is zero has its target in the opcode when it is near.
testjeq.q r1, r1, 127
// CHECK-INST: testjeq.q	r1, r1, 127{{ *}}; encoding: [0xc3,0x11,0x7f]

testjne.l r15, r15, -128
// CHECK-INST: testjne.l	r15, r15, -128{{ *}}; encoding: [0xc3,0x4f,0x80]

testjeq.q r1, r1, 128
// CHECK-INST: testjeq.q	r1, r1, 128{{ *}}; encoding: [0xcb,0x72,0x11,0x80,0x00]

testjmi.q r1, r1, 5
// CHECK-INST: testjmi.q	r1, r1, 5{{ *}}; encoding: [0xc7,0x36,0x11,0x05]

testjeq.b r1, r1, 5
// CHECK-INST: testjeq.b	r1, r1, 5{{ *}}; encoding: [0xcb,0xd5,0x22,0x11,0x05]

testjne.w r2, r3, -300
// CHECK-INST: testjne.w	r2, r3, -300{{ *}}; encoding: [0xcf,0xd5,0x73,0x23,0xd4,0xfe]

lcall r1, [r2]
// CHECK-INST: lcall	r1, [r2]                        ; encoding: [0xc7,0xc6,0x00,0x82]

ljmp r1, [r2]
// CHECK-INST: ljmp	r1, [r2]                        ; encoding: [0xc7,0xc6,0x40,0x82]

clmulh.q [r2], r1
// CHECK-INST: clmulh.q	[r2], r1                        ; encoding: [0xc7,0xc6,0xc0,0x82]

seglea.q [ds:r2 + r3 * 8], r1
// CHECK-INST: seglea.q	[ds:r2 + r3 * 8], r1                ; encoding: [0xcf,0xc4,0xf0,0xbc,0x82,0x23]

incf.q r1
// CHECK-INST: incf.q	r1                              ; encoding: [0xc7,0xd3,0xf2,0x01]

decf.q r1
// CHECK-INST: decf.q	r1                              ; encoding: [0xc7,0xd3,0xf2,0x11]

cmp.q [r1], [r2]
// CHECK-INST: cmp.q	[r1], [r2]                      ; encoding: [0xc7,0xc9,0xc0,0x82]

extsq.b [r1], [r2]
// CHECK-INST: extsq.b	[r1], [r2]                      ; encoding: [0xc7,0xce,0x00,0x82]

rol.q 4, [r2]
// CHECK-INST: rol.q	4, [r2]                         ; encoding: [0xc7,0xd1,0xe2,0x02]

btest 3, [r2]
// CHECK-INST: btest	3, [r2]                         ; encoding: [0xc7,0xd2,0x21,0x82]

wrseg r1, ds
// CHECK-INST: wrseg	r1, ds                          ; encoding: [0xc7,0xd3,0x31,0x81]

rdcr 1, r2
// CHECK-INST: rdcr	1, r2                           ; encoding: [0xcb,0xf1,0x42,0x00,0x01]

rdcr ptcr, r2
// CHECK-INST: rdcr	0, r2                           ; encoding: [0xcb,0xf1,0x42,0x00,0x00]

wrcr r2, 1
// CHECK-INST: wrcr	r2, 1                           ; encoding: [0xcb,0xf1,0x52,0x00,0x01]

wrcr r2, ascr
// CHECK-INST: wrcr	r2, 1                           ; encoding: [0xcb,0xf1,0x52,0x00,0x01]
wrcr r1, pmc
// CHECK-INST: wrcr	r1, 4352                        ; encoding: [0xcb,0xf1,0x51,0x11,0x00]

rdflags r1
// CHECK-INST: rdflags	r1                              ; encoding: [0xc7,0xd3,0x32,0x21]

wrflags r1
// CHECK-INST: wrflags	r1                              ; encoding: [0xc7,0xd3,0x32,0x31]

rdstatus r3
// CHECK-INST: rdstatus	r3                              ; encoding: [0xc7,0xd3,0x32,0x43]

rdtime r3
// CHECK-INST: rdtime	r3                              ; encoding: [0xc7,0xd3,0xb2,0x33]

wrstatus r4
// CHECK-INST: wrstatus	r4                              ; encoding: [0xc7,0xd3,0x32,0x54]

mulhu.q r1, r2
// CHECK-INST: mulhu.q	r1, r2                          ; encoding: [0xc7,0xd3,0x6d,0x12]

mulhs.q r1, r2
// CHECK-INST: mulhs.q	r1, r2                          ; encoding: [0xc7,0xd3,0x2d,0x12]

mulhsu.q r1, r2
// CHECK-INST: mulhsu.q	r1, r2                          ; encoding: [0xc7,0xd3,0xad,0x12]

extract.q 4, r1, r2
// CHECK-INST: extract.q	4, r1, r2               ; encoding: [0xcb,0xf0,0x70,0x09,0x04]

movne.q r1, [r2]
// CHECK-INST: movne.q	r1, [r2]                        ; encoding: [0xcb,0xf0,0x38,0x18,0x82]

moveq.l [r2], r1
// CHECK-INST: moveq.l	[r2], r1                        ; encoding: [0xcb,0xf0,0x28,0x90,0x82]

ijlt.l r1, r2, -100
// CHECK-INST: ijlt.l	r1, r2, -100                    ; encoding: [0xcb,0xd4,0x8c,0x12,0x9c]

ijne.w r1, r2, 1000
// CHECK-INST: ijne.w	r1, r2, 1000                    ; encoding: [0xcf,0xd5,0x43,0x12,0xe8,0x03]

ijmp.q r1, r2, 0
// CHECK-INST: ijmp.q	r1, r2, 0                       ; encoding: [0xcb,0xd4,0xc0,0x12,0x00]

bndsii.q r1, [r2], r3
// CHECK-INST: bndsii.q	r1, [r2], r3                    ; encoding: [0xcb,0xf0,0x34,0x09,0x82]

bndsii.q r1, r2, r3
// CHECK-INST: bndsii.q	r1, r2, r3                      ; encoding: [0xcb,0xf0,0x70,0x81,0x23]

bnduxx.l r1, [r2], r3
// CHECK-INST: bnduxx.l	r1, [r2], r3                    ; encoding: [0xcb,0xf0,0x27,0x89,0x82]

bnduxx.l r1, r2, r3
// CHECK-INST: bnduxx.l	r1, r2, r3                      ; encoding: [0xcb,0xf0,0x60,0xf1,0x23]

divmodu.q [r2], r1, r3
// CHECK-INST: divmodu.q	[r2], r1, r3            ; encoding: [0xcb,0xf0,0x39,0x89,0x82]

divmodu.q r2, r1, r3
// CHECK-INST: divmodu.q	r2, r1, r3              ; encoding: [0xcb,0xf0,0x71,0x12,0x13]

divmods.l [r2], r1, r3
// CHECK-INST: divmods.l	[r2], r1, r3            ; encoding: [0xcb,0xf0,0x29,0x09,0x82]

divmods.l r2, r1, r3
// CHECK-INST: divmods.l	r2, r1, r3              ; encoding: [0xcb,0xf0,0x61,0x02,0x13]

fetchadd.q/relaxed r1, [r2]
// CHECK-INST: fetchadd.q/relaxed	r1, [r2]        ; encoding: [0xcb,0xf0,0x3b,0x00,0x82]

fetchxor.l/seqcst r1, [r2]
// CHECK-INST: fetchxor.l/seqcst	r1, [r2]        ; encoding: [0xcb,0xf0,0x2c,0x60,0x82]

cmpxchg.q/seqcst r1, r3, [r2]
// CHECK-INST: cmpxchg.q/seqcst	r1, r3, [r2]            ; encoding: [0xcb,0xf0,0x32,0x09,0x82]

LEN 17, bndsii.q r1, r2, r3
// CHECK-INST: len 17, bndsii.q	r1, r2, r3 ; encoding: [0xfb,0xf0,0x70,0x81,0x23,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00]

LEN 6, cmpjeq.b r0, r0, 0
// CHECK-INST: len 6, cmpjeq.b	r0, r0, 0 ; encoding: [0xce,0x82,0x00,0x00,0x00,0x00]

LEN 14, add.q 0, [r0 + 0]
// CHECK-INST: len 14, add.q	0, [r0 + 0] ; encoding: [0xef,0xc6,0xd4,0x40,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00]

LEN 7, jmp 0
// CHECK-INST: len 7, jmp	0 ; encoding: [0xd0,0x00,0x00,0x00,0x00,0x00,0x00]

afence
// CHECK-INST: afence                                  ; encoding: [0x98,0x8a]

rfence
// CHECK-INST: rfence                                  ; encoding: [0x98,0x88]

wfence
// CHECK-INST: wfence                                  ; encoding: [0x98,0x89]

specfence
// CHECK-INST: specfence                               ; encoding: [0xcb,0xf0,0x41,0x6a,0x10]

invtlb
// CHECK-INST: invtlb                                  ; encoding: [0xc7,0xd3,0xf2,0x51]

invasid 0xff05
// CHECK-INST: invasid	65285                           ; encoding: [0xcf,0xd3,0xf2,0x52,0x05,0xff]

invpage r1
// CHECK-INST: invpage	r1                              ; encoding: [0xc7,0xd3,0xb2,0x71]

invpage [r1 + 8]
// CHECK-INST: invpage	[r1 + 8]                        ; encoding: [0xcb,0xc6,0x1f,0xc4,0x08]

cpuid r1
// CHECK-INST: cpuid	r1                                ; encoding: [0xc7,0xd3,0xb2,0x51]

ptquery 1, r1, r2
// CHECK-INST: ptquery	1, r1, r2               ; encoding: [0xc7,0xd4,0xb1,0x12]

ptquery 4, [r1 + 8], r2
// CHECK-INST: ptquery	4, [r1 + 8], r2         ; encoding: [0xcb,0xc5,0x21,0x44,0x08]

vtop r1, r2
// CHECK-INST: vtop	r1, r2                  ; encoding: [0xc7,0xd3,0x6f,0x12]

swpt r1
// CHECK-INST: swpt	r1                      ; encoding: [0xc7,0xd3,0xb2,0x61]

swpta r1, r2
// CHECK-INST: swpta	r1, r2                  ; encoding: [0xc7,0xd3,0x2f,0x12]

flshdcache [r1 + 8]
// CHECK-INST: flshdcache	[r1 + 8]                ; encoding: [0xcb,0xc6,0x1d,0x44,0x08]

invdcache [r1 + 8]
// CHECK-INST: invdcache	[r1 + 8]                ; encoding: [0xcb,0xc6,0x1d,0xc4,0x08]

wrbkdcache [r1 + 8]
// CHECK-INST: wrbkdcache	[r1 + 8]                ; encoding: [0xcb,0xc6,0x1f,0x44,0x08]

invicache [r1 + 8]
// CHECK-INST: invicache	[r1 + 8]                ; encoding: [0xcb,0xc6,0x1e,0x44,0x08]

synccache [r1 + 8]
// CHECK-INST: synccache	[r1 + 8]                ; encoding: [0xcb,0xc6,0x1e,0xc4,0x08]

prefetch [r1 + 8]
// CHECK-INST: prefetch	[r1 + 8]                        ; encoding: [0xcb,0xc6,0x1c,0x44,0x08]

prefetchnt [r1 + 8]
// CHECK-INST: prefetchnt	[r1 + 8]                ; encoding: [0xcb,0xc6,0x1c,0xc4,0x08]

bkpt
// CHECK-INST: bkpt                                    ; encoding: [0x03]

illegal
// CHECK-INST: illegal                                 ; encoding: [0x00]

relax
// CHECK-INST: relax                                   ; encoding: [0x98,0x85]

yield
// CHECK-INST: yield                                   ; encoding: [0x98,0x84]

reset
// CHECK-INST: reset                                   ; encoding: [0x98,0x83]

trace 165
// CHECK-INST: trace	165                             ; encoding: [0xcf,0xd3,0xf2,0x50,0xa5,0x00]

rdpmc 2, r3
// CHECK-INST: rdpmc	2, r3                           ; encoding: [0xcf,0xd3,0xb2,0x43,0x02,0x00]

movacq.q [r1 + 8], r2
// CHECK-INST: movacq.q	[r1 + 8], r2                    ; encoding: [0xcf,0xf0,0x3e,0x09,0x44,0x08]

movrel.w r2, [r1 + 8]
// CHECK-INST: movrel.w	r2, [r1 + 8]                    ; encoding: [0xcf,0xf0,0x1e,0x01,0x44,0x08]

movnt.b r2, [r1 + 8]
// CHECK-INST: movnt.b	r2, [r1 + 8]                    ; encoding: [0xcb,0xc4,0x29,0x44,0x08]

movuu.l [r1 + 8], [r2 + 16]
// CHECK-INST: movuu.l	[r1 + 8], [r2 + 16]             ; encoding: [0xcf,0xcc,0xa2,0x48,0x10,0x08]

movuc.q [r1 + 8], [r2 + 16]
// CHECK-INST: movuc.q	[r1 + 8], [r2 + 16]             ; encoding: [0xcf,0xca,0xe2,0x48,0x10,0x08]

movuc.l [r1 + 8], r2
// CHECK-INST: movuc.l	[r1 + 8], r2                    ; encoding: [0xcb,0xc0,0xb9,0x44,0x08]

movcu.q [r1 + 8], [r2 + 16]
// CHECK-INST: movcu.q	[r1 + 8], [r2 + 16]             ; encoding: [0xcf,0xcb,0xe2,0x48,0x10,0x08]

movcu.b r1, [r2 + 16]
// CHECK-INST: movcu.b	r1, [r2 + 16]                   ; encoding: [0xcb,0xc0,0x30,0xc8,0x10]

movcu.q -2, [r2 + 16]
// CHECK-INST: movcu.q	-2, [r2 + 16]                   ; encoding: [0xcf,0xc6,0xd0,0x48,0x10,0xfe]

invasid 5
// CHECK-INST: invasid	5

save r1
// CHECK-INST: save	r1                              ; encoding: [0xc7,0xd3,0x72,0x21]

restore r2
// CHECK-INST: restore	r2                              ; encoding: [0xc7,0xd3,0x72,0x32]

ssave r3
// CHECK-INST: ssave	r3                              ; encoding: [0xc7,0xd3,0x72,0x43]

srestore r15
// CHECK-INST: srestore	r15                             ; encoding: [0xc7,0xd3,0x72,0x5f]

rep r15, mov.q r2, r3
// CHECK-INST: rep	r15, mov.q	r2, r3 ; encoding: [0xc2,0x76,0x0f,0x81,0x23]

repeq r9, cmp.q r2, r3
// CHECK-INST: repeq	r9, cmp.q	r2, r3 ; encoding: [0xc2,0x76,0x29,0x87,0x23]

repne r2, cmp.b r0, [r1++]
// CHECK-INST: repne	r2, cmp.b	r0, [r1++] ; encoding: [0xc2,0x76,0x32,0xc5,0x40,0x34,0x8c]

rep r1, xchg.q r4, r5
// CHECK-INST: rep	r1, xchg.q	r4, r5 ; encoding: [0xc2,0x76,0x01,0xc2,0x7d,0x45]

repgt r1, mov.q r4, [ds:r2 + 0x1234]
// CHECK-INST: repgt	r1, mov.q	r4, [ds:r2 + 4660] ; encoding: [0xc2,0x76,0xf1,0xcc,0x9a,0x31,0x02,0x34,0x12]

len 6, rep r15, Len 8, bndsii.q r1, r2, r3
// CHECK-INST: len 6, rep	r15, len 8, bndsii.q	r1, r2, r3 ; encoding: [0xce,0x76,0x0f,0x00,0x00,0x00,0xd7,0xf0,0x70,0x81,0x23,0x00,0x00,0x00]

tarm r2, r3
// CHECK-INST: tarm	r2, r3                          ; encoding: [0xc7,0xd3,0xee,0x23]

tcancel
// CHECK-INST: tcancel                                 ; encoding: [0x98,0x8b]

djt.l r1, 8
// CHECK-INST: djmp.l	r1, 8                           ; encoding: [0xcb,0xd4,0x90,0x01,0x08]

rept r2, mov.b r1, [r3++]
// CHECK-INST: rep	r2, mov.b	r1, [r3++]
