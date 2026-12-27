; REQUIRES: bedrock-registered-target
; RUN: llvm-mc -triple=bedrock -show-encoding < %s \
; RUN:   | FileCheck %s --check-prefixes=CHECK-INST
; RUN: llvm-mc -triple=bedrock -show-encoding < %s \
; RUN:   | sed '/.text/d' | sed 's/.*encoding: //g' \
; RUN:   | llvm-mc -triple=bedrock -disassemble -show-encoding \
; RUN:   | FileCheck %s --check-prefixes=CHECK-INST

pushp 3
// CHECK-INST: pushp	3                               ; encoding: [0x13]

popp 4
// CHECK-INST: popp	4                               ; encoding: [0x1c]

setf 10
// CHECK-INST: setf	10                              ; encoding: [0xc3,0xb9,0x1a]

calleq r1
// CHECK-INST: calleq	r1                              ; encoding: [0xc7,0xd9,0x80,0x21]

jeq.q r1
// CHECK-INST: jeq.q	r1                              ; encoding: [0xc7,0xd9,0x83,0x21]

bset r1, r2
// CHECK-INST: bset	r1, r2                          ; encoding: [0xc2,0x02,0x12]

lcall r1, r2
// CHECK-INST: lcall	r1, r2                          ; encoding: [0xc3,0x01,0x12]

seglea.q r1, r2
// CHECK-INST: seglea.q	r1, r2                          ; encoding: [0xc3,0x18,0x12]

movt.q r1, r2
// CHECK-INST: movt.q	r1, r2                          ; encoding: [0xc7,0xd1,0x70,0x12]

movt.q [r2], r1
// CHECK-INST: movt.q	[r2], r1                        ; encoding: [0xcb,0xf1,0x1d,0x00,0x82]

movt.q r1, [r2]
// CHECK-INST: movt.q	r1, [r2]                        ; encoding: [0xcb,0xf1,0x1d,0x80,0x82]

movf.q r1, r2
// CHECK-INST: movf.q	r1, r2                          ; encoding: [0xc7,0xd1,0x71,0x12]

movf.q 0, r1
// CHECK-INST: movf.q	0, r1                           ; encoding: [0xcf,0xf4,0x00,0xec,0x44,0x00]

movf.q r1, [r2]
// CHECK-INST: movf.q	r1, [r2]                        ; encoding: [0xcb,0xf1,0x1d,0x88,0x82]

call 1000
// CHECK-INST: call	1000                            ; encoding: [0xcb,0xbc,0x02,0xe8,0x03]

calleq -200
// CHECK-INST: calleq	-200                            ; encoding: [0xcb,0xb8,0x02,0x38,0xff]

callz -200
// CHECK-INST: calleq	-200                            ; encoding: [0xcb,0xb8,0x02,0x38,0xff]

clz.q [r2], r1
// CHECK-INST: clz.q	[r2], r1                        ; encoding: [0xc7,0xca,0xe8,0x82]

ctz.l 7, r1
// CHECK-INST: ctz.l	7, r1                           ; encoding: [0xcf,0xf4,0x01,0x32,0x84,0x07]

minu.q [r2], r1
// CHECK-INST: minu.q	[r2], r1                        ; encoding: [0xc7,0xc9,0xe8,0x82]

maxs.q r1, [r2]
// CHECK-INST: maxs.q	r1, [r2]                        ; encoding: [0xc7,0xcd,0xd0,0x82]

popcnt.q [r2], r1
// CHECK-INST: popcnt.q	[r2], r1                        ; encoding: [0xc7,0xcb,0xf8,0x82]

mul.q [r2], r1
// CHECK-INST: mul.q	[r2], r1                        ; encoding: [0xc7,0xcb,0xe8,0x82]

divu.q [r2], r1
// CHECK-INST: divu.q	[r2], r1                        ; encoding: [0xc7,0xcb,0xc8,0x82]

bset r1, [r2]
// CHECK-INST: bset	r1, [r2]                        ; encoding: [0xc7,0xcc,0x10,0x82]

djeq r1, [r2]
// CHECK-INST: djeq	r1, [r2]                        ; encoding: [0xc7,0xda,0x10,0x82]

djt r1, [r2]
// CHECK-INST: djt	r1, [r2]                        ; encoding: [0xc7,0xda,0x00,0x82]

djne r1, r2
// CHECK-INST: djne	r1, r2                          ; encoding: [0xc7,0xd1,0x03,0x12]

cmpjeq.l r1, r2, 1000
// CHECK-INST: cmpjeq.l	r1, r2, 1000                    ; encoding: [0xcf,0xd0,0x62,0x12,0xe8,0x03]

testjne.q r3, r4, -200
// CHECK-INST: testjne.q	r3, r4, -200            ; encoding: [0xcf,0xd0,0xf3,0x34,0x38,0xff]

cmpjlt.b r1, r2, 100
// CHECK-INST: cmpjlt.b	r1, r2, 100                     ; encoding: [0xcb,0xd0,0x0c,0x12,0x64]

testjeq.q r3, r4, -5
// CHECK-INST: testjeq.q	r3, r4, -5              ; encoding: [0xcb,0xd0,0xb2,0x34,0xfb]

lcall r1, [r2]
// CHECK-INST: lcall	r1, [r2]                        ; encoding: [0xc7,0xce,0x10,0x82]

ljmp r1, [r2]
// CHECK-INST: ljmp	r1, [r2]                        ; encoding: [0xc7,0xce,0x18,0x82]

clmulh.q [r2], r1
// CHECK-INST: clmulh.q	[r2], r1                        ; encoding: [0xc7,0xca,0xd8,0x82]

seglea.q [ds:r2 + r3], r1
// CHECK-INST: seglea.q	[ds:r2 + r3], r1                ; encoding: [0xcf,0xc8,0xc0,0xbc,0x82,0x23]

incf.q r1
// CHECK-INST: incf.q	r1                              ; encoding: [0xc3,0xb0,0xd1]

decf.q r1
// CHECK-INST: decf.q	r1                              ; encoding: [0xc3,0xb0,0xc1]

cmp.q [r1], [r2]
// CHECK-INST: cmp.q	[r1], [r2]                      ; encoding: [0xc7,0xc0,0xc0,0x82]

extsq.b [r1], [r2]
// CHECK-INST: extsq.b	[r1], [r2]                      ; encoding: [0xc7,0xc1,0x80,0x82]

rol.q 4, [r2]
// CHECK-INST: rol.q	4, [r2]                         ; encoding: [0xc7,0xd4,0xc2,0x02]

btest 3, [r2]
// CHECK-INST: btest	3, [r2]                         ; encoding: [0xc7,0xdc,0x61,0x82]

wrseg r1, ds
// CHECK-INST: wrseg	r1, ds                          ; encoding: [0xc3,0xbf,0x01]

rdcr 1, r2
// CHECK-INST: rdcr	1, r2                           ; encoding: [0xcb,0xf0,0x30,0x00,0x12]

rdcr ptcr, r2
// CHECK-INST: rdcr	0, r2                           ; encoding: [0xcb,0xf0,0x30,0x00,0x02]

wrcr r2, 1
// CHECK-INST: wrcr	r2, 1                           ; encoding: [0xcb,0xf0,0x40,0x00,0x12]

wrcr r2, ascr
// CHECK-INST: wrcr	r2, 1                           ; encoding: [0xcb,0xf0,0x40,0x00,0x12]

rdflags r1
// CHECK-INST: rdflags	r1                              ; encoding: [0xc3,0xb4,0x31]

wrflags r1
// CHECK-INST: wrflags	r1                              ; encoding: [0xc3,0xb4,0xc1]

rdstatus r3
// CHECK-INST: rdstatus	r3                              ; encoding: [0xc3,0xb4,0x73]

rdtime r3
// CHECK-INST: rdtime	r3                              ; encoding: [0xc3,0xb4,0x83]

wrstatus r4
// CHECK-INST: wrstatus	r4                              ; encoding: [0xc3,0xb5,0x24]

mulhu.q r1, r2
// CHECK-INST: mulhu.q	r1, r2                          ; encoding: [0xc3,0x1d,0x12]

mulhs.q r1, r2
// CHECK-INST: mulhs.q	r1, r2                          ; encoding: [0xc3,0x1b,0x12]

mulhsu.q r1, r2
// CHECK-INST: mulhsu.q	r1, r2                          ; encoding: [0xc3,0x1c,0x12]

extract.q 4, r1, r2
// CHECK-INST: extract.q	4, r1, r2               ; encoding: [0xcb,0xf0,0x1c,0x09,0x04]

movne.q r1, [r2]
// CHECK-INST: movne.q	r1, [r2]                        ; encoding: [0xcb,0xf1,0x1d,0x98,0x82]

moveq.l [r2], r1
// CHECK-INST: moveq.l	[r2], r1                        ; encoding: [0xcb,0xf1,0x19,0x10,0x82]

ijt r1, r2, [r3]
// CHECK-INST: ijt	r1, r2, [r3]                    ; encoding: [0xcb,0xf1,0x30,0x09,0x03]

ijne r1, r2, [r3]
// CHECK-INST: ijne	r1, r2, [r3]                    ; encoding: [0xcb,0xf1,0x31,0x89,0x03]

ijt r1, r2, r3
// CHECK-INST: ijt	r1, r2, r3                      ; encoding: [0xcb,0xf0,0x20,0x01,0x23]

bndsii.q r1, [r2], r3
// CHECK-INST: bndsii.q	r1, [r2], r3                    ; encoding: [0xcb,0xf1,0x0c,0x09,0x82]

bndsii.q r1, r2, r3
// CHECK-INST: bndsii.q	r1, r2, r3                      ; encoding: [0xcb,0xf0,0x0c,0x01,0x23]

bnduxx.l r1, [r2], r3
// CHECK-INST: bnduxx.l	r1, [r2], r3                    ; encoding: [0xcb,0xf1,0x0b,0x89,0x82]

bnduxx.l r1, r2, r3
// CHECK-INST: bnduxx.l	r1, r2, r3                      ; encoding: [0xcb,0xf0,0x08,0x71,0x23]

divmodu.q [r2], r1, r3
// CHECK-INST: divmodu.q	[r2], r1, r3            ; encoding: [0xcb,0xf1,0x1c,0x89,0x82]

divmodu.q r2, r1, r3
// CHECK-INST: divmodu.q	r2, r1, r3              ; encoding: [0xcb,0xf0,0x0c,0x92,0x13]

divmods.l [r2], r1, r3
// CHECK-INST: divmods.l	[r2], r1, r3            ; encoding: [0xcb,0xf1,0x18,0x09,0x82]

divmods.l r2, r1, r3
// CHECK-INST: divmods.l	r2, r1, r3              ; encoding: [0xcb,0xf0,0x08,0x82,0x13]

fetchadd.q/relaxed r1, [r2]
// CHECK-INST: fetchadd.q/relaxed	r1, [r2]        ; encoding: [0xcb,0xf1,0x2c,0x00,0x82]

fetchxor.l/seqcst r1, [r2]
// CHECK-INST: fetchxor.l/seqcst	r1, [r2]        ; encoding: [0xcb,0xf1,0x29,0x20,0x82]

cmpxchg.q/seqcst r1, r3, [r2]
// CHECK-INST: cmpxchg.q/seqcst	r1, r3, [r2]            ; encoding: [0xcb,0xf1,0x4e,0x09,0x82]

bndsii.q r1, r2, r3 : LEN 17
// CHECK-INST: bndsii.q	r1, r2, r3 : LEN 17             ; encoding: [0xfb,0xf0,0x0c,0x01,0x23,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00]

bndsii.q r1, r2, r3 : LEN 8, 0xaa, 0xbb, NOP
// CHECK-INST: bndsii.q	r1, r2, r3 : LEN 8, 0xaa, 0xbb, NOP ; encoding: [0xd7,0xf0,0x0c,0x01,0x23,0xaa,0xbb,0x01]

cmpjeq.b r0, r0, 0 : LEN 6
// CHECK-INST: cmpjeq.b	r0, r0, 0 : LEN 6               ; encoding: [0xcf,0xd0,0x42,0x00,0x00,0x00]

add.q 0, [r0 + 0] : LEN 14
// CHECK-INST: add.q	0, [r0 + 0] : LEN 14            ; encoding: [0xef,0x98,0xc0,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00]

jmp 0 : LEN 7
// CHECK-INST: jmp	0 : LEN 7                       ; encoding: [0xd3,0xbc,0x07,0x00,0x00,0x00,0x00]

afence
// CHECK-INST: afence                                  ; encoding: [0x0c]

rfence
// CHECK-INST: rfence                                  ; encoding: [0x0a]

wfence
// CHECK-INST: wfence                                  ; encoding: [0x0b]

specfence
// CHECK-INST: specfence                               ; encoding: [0xcb,0xf1,0x52,0x00,0x00]

invtlb
// CHECK-INST: invtlb                                  ; encoding: [0xc3,0xbc,0x05]

invasid 0xff05
// CHECK-INST: invasid	65285                           ; encoding: [0xcb,0xbc,0x04,0x05,0xff]

invpage r1
// CHECK-INST: invpage	r1                              ; encoding: [0xc3,0xb4,0x61]

invpage [r1 + 8]
// CHECK-INST: invpage	[r1 + 8]                        ; encoding: [0xc7,0xa3,0x44,0x08]

cpuid r1
// CHECK-INST: cpuid	r1                                ; encoding: [0xc3,0xb4,0x01]

ptquery 1, r1, r2
// CHECK-INST: ptquery	1, r1, r2               ; encoding: [0xc7,0xd9,0xc1,0x12]

ptquery 4, [r1 + 8], r2
// CHECK-INST: ptquery	4, [r1 + 8], r2         ; encoding: [0xcb,0xdb,0x21,0x44,0x08]

vtop r1, r2
// CHECK-INST: vtop	r1, r2                  ; encoding: [0xc3,0x07,0x12]

swpt r1
// CHECK-INST: swpt	r1                      ; encoding: [0xc3,0xb4,0x91]

swpta r1, r2
// CHECK-INST: swpta	r1, r2                  ; encoding: [0xc3,0x06,0x12]

flshdcache [r1 + 8]
// CHECK-INST: flshdcache	[r1 + 8]                ; encoding: [0xc7,0xa1,0xc4,0x08]

invdcache [r1 + 8]
// CHECK-INST: invdcache	[r1 + 8]                ; encoding: [0xc7,0xa2,0x44,0x08]

wrbkdcache [r1 + 8]
// CHECK-INST: wrbkdcache	[r1 + 8]                ; encoding: [0xc7,0xa8,0xc4,0x08]

invicache [r1 + 8]
// CHECK-INST: invicache	[r1 + 8]                ; encoding: [0xc7,0xa2,0xc4,0x08]

synccache [r1 + 8]
// CHECK-INST: synccache	[r1 + 8]                ; encoding: [0xc7,0xa8,0x44,0x08]

prefetch [r1 + 8]
// CHECK-INST: prefetch	[r1 + 8]                        ; encoding: [0xc7,0xa4,0x44,0x08]

prefetchnt [r1 + 8]
// CHECK-INST: prefetchnt	[r1 + 8]                ; encoding: [0xc7,0xa4,0xc4,0x08]

bkpt
// CHECK-INST: bkpt                                    ; encoding: [0x07]

illegal
// CHECK-INST: illegal                                 ; encoding: [0x00]

relax
// CHECK-INST: relax                                   ; encoding: [0x08]

yield
// CHECK-INST: yield                                   ; encoding: [0x09]

reset
// CHECK-INST: reset                                   ; encoding: [0xae,0x01]

trace 165
// CHECK-INST: trace	165                             ; encoding: [0xcb,0xbc,0x0a,0xa5,0x00]

rdpmc 2, r3
// CHECK-INST: rdpmc	2, r3                           ; encoding: [0xcb,0xb4,0x53,0x02,0x00]

movacq.q [r1 + 8], r2
// CHECK-INST: movacq.q	[r1 + 8], r2                    ; encoding: [0xcf,0xf1,0x50,0xc1,0x44,0x08]

movrel.w r2, [r1 + 8]
// CHECK-INST: movrel.w	r2, [r1 + 8]                    ; encoding: [0xcf,0xf1,0x51,0x41,0x44,0x08]

movnt.b r2, [r1 + 8]
// CHECK-INST: movnt.b	r2, [r1 + 8]                    ; encoding: [0xcb,0xce,0x21,0x44,0x08]

movuu.l [r1 + 8], [r2 + 16]
// CHECK-INST: movuu.l	[r1 + 8], [r2 + 16]             ; encoding: [0xcf,0xc7,0xa2,0x48,0x10,0x08]

movuc.q [r1 + 8], [r2 + 16]
// CHECK-INST: movuc.q	[r1 + 8], [r2 + 16]             ; encoding: [0xcf,0xc6,0xe2,0x48,0x10,0x08]

movuc.b r1, r2
// CHECK-INST: movuc.b	r1, r2                          ; encoding: [0xc2,0x41,0x12]

movuc.w r1, [r2 + 16]
// CHECK-INST: movuc.w	r1, [r2 + 16]                   ; encoding: [0xcb,0xce,0x48,0xc8,0x10]

movuc.l [r1 + 8], r2
// CHECK-INST: movuc.l	[r1 + 8], r2                    ; encoding: [0xcb,0xca,0x89,0x44,0x08]

movcu.q [r1 + 8], [r2 + 16]
// CHECK-INST: movcu.q	[r1 + 8], [r2 + 16]             ; encoding: [0xcf,0xc5,0xe2,0x48,0x10,0x08]

movcu.b r1, [r2 + 16]
// CHECK-INST: movcu.b	r1, [r2 + 16]                   ; encoding: [0xcb,0xce,0x00,0xc8,0x10]

movcu.q -2, [r2 + 16]
// CHECK-INST: movcu.q	-2, [r2 + 16]                   ; encoding: [0xd3,0xf4,0x01,0x4e,0x48,0x10,0xfe]

invasid 5
// CHECK-INST: invasid	5

save r1
// CHECK-INST: save	r1                              ; encoding: [0xc3,0xb5,0x81]

restore r2
// CHECK-INST: restore	r2                              ; encoding: [0xc3,0xb5,0x92]

ssave r3
// CHECK-INST: ssave	r3                              ; encoding: [0xc3,0xb5,0xa3]

srestore r15
// CHECK-INST: srestore	r15                             ; encoding: [0xc3,0xb5,0xbf]

rep r15, (mov.q r2, r3)
// CHECK-INST: rep	r15, (mov.q	r2, r3)         ; encoding: [0xc3,0xbe,0x0f,0x81,0x23]

repeq r9, (cmp.q r2, r3)
// CHECK-INST: repeq	r9, (cmp.q	r2, r3)         ; encoding: [0xc3,0xbe,0x29,0x87,0x23]

repne r2, (cmp.b r0, [r1++])
// CHECK-INST: repne	r2, (cmp.b	r0, [r1++])     ; encoding: [0xc3,0xbe,0x32,0xc4,0x60,0x34,0x8c]

rep r1, (xchg.q r4, r5)
// CHECK-INST: rep	r1, (xchg.q	r4, r5)         ; encoding: [0xc3,0xbe,0x01,0x91,0x45]

repgt r1, (mov.q r4, [ds:r2 + 0x1234])
// CHECK-INST: repgt	r1, (mov.q	r4, [ds:r2 + 4660]) ; encoding: [0xc3,0xbe,0xf1,0xcc,0x1a,0x31,0x02,0x34,0x12]

rep r15, (bndsii.q r1, r2, r3 : LEN 8) : LEN 6
// CHECK-INST: rep	r15, (bndsii.q	r1, r2, r3 : LEN 8) : LEN 6 ; encoding: [0xcf,0xbe,0x0f,0x00,0x00,0x00,0xd7,0xf0,0x0c,0x01,0x23,0x00,0x00,0x00]

rep r15, (bndsii.q r1, r2, r3 : LEN 8, NOP, 0xab, ILLEGAL) : LEN 6, NOP, ILLEGAL, 0xfe
// CHECK-INST: rep	r15, (bndsii.q	r1, r2, r3 : LEN 8, NOP, 0xab, ILLEGAL) : LEN 6, NOP, ILLEGAL, 0xfe ; encoding: [0xcf,0xbe,0x0f,0x01,0x00,0xfe,0xd7,0xf0,0x0c,0x01,0x23,0x01,0xab,0x00]

tarm r2, r3
// CHECK-INST: tarm	r2, r3                          ; encoding: [0xc3,0x04,0x23]

tcancel
// CHECK-INST: tcancel                                 ; encoding: [0xae,0x02]
