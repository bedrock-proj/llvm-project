; REQUIRES: bedrock-registered-target
; RUN: llvm-mc -triple=bedrock -show-encoding %s | FileCheck %s
; RUN: llvm-mc -triple=bedrock %s | llvm-mc -triple=bedrock -show-encoding | FileCheck %s
; RUN: llvm-mc -triple=bedrock -show-encoding < %s \
; RUN:   | sed '/.text/d' | sed 's/.*encoding: //g' \
; RUN:   | llvm-mc -triple=bedrock -disassemble -show-encoding | FileCheck %s

; The approximate floating-point functions.
; CHECK: fsina.s f1, f2 ; encoding: [0xc7,0xed,0x4d,0x12]
fsina.s f1, f2
; CHECK: fsina.d f4, f3 ; encoding: [0xc7,0xed,0xcd,0x43]
fsina.d f4, f3
; CHECK: fcosa.s f6, f9 ; encoding: [0xc7,0xed,0x45,0x69]
fcosa.s f6, f9
; CHECK: fcosa.d f9, f10 ; encoding: [0xc7,0xed,0xc5,0x9a]
fcosa.d f9, f10
; CHECK: ftana.s f11, f0 ; encoding: [0xc7,0xed,0x4f,0xb0]
ftana.s f11, f0
; CHECK: ftana.d f14, f1 ; encoding: [0xc7,0xed,0xcf,0xe1]
ftana.d f14, f1
; CHECK: fasina.s f0, f7 ; encoding: [0xc7,0xed,0x42,0x07]
fasina.s f0, f7
; CHECK: fasina.d f3, f8 ; encoding: [0xc7,0xed,0xc2,0x38]
fasina.d f3, f8
; CHECK: facosa.s f5, f14 ; encoding: [0xc7,0xed,0x41,0x5e]
facosa.s f5, f14
; CHECK: facosa.d f8, f15 ; encoding: [0xc7,0xed,0xc1,0x8f]
facosa.d f8, f15
; CHECK: fatana.s f10, f5 ; encoding: [0xc7,0xed,0x43,0xa5]
fatana.s f10, f5
; CHECK: fatana.d f13, f6 ; encoding: [0xc7,0xed,0xc3,0xd6]
fatana.d f13, f6
; CHECK: fsinha.s f15, f12 ; encoding: [0xc7,0xed,0x4e,0xfc]
fsinha.s f15, f12
; CHECK: fsinha.d f2, f13 ; encoding: [0xc7,0xed,0xce,0x2d]
fsinha.d f2, f13
; CHECK: fcosha.s f4, f3 ; encoding: [0xc7,0xed,0x46,0x43]
fcosha.s f4, f3
; CHECK: fcosha.d f7, f4 ; encoding: [0xc7,0xed,0xc6,0x74]
fcosha.d f7, f4
; CHECK: ftanha.s f9, f10 ; encoding: [0xc7,0xed,0x50,0x9a]
ftanha.s f9, f10
; CHECK: ftanha.d f12, f11 ; encoding: [0xc7,0xed,0xd0,0xcb]
ftanha.d f12, f11
; CHECK: fatanha.s f14, f1 ; encoding: [0xc7,0xed,0x44,0xe1]
fatanha.s f14, f1
; CHECK: fatanha.d f1, f2 ; encoding: [0xc7,0xed,0xc4,0x12]
fatanha.d f1, f2
; CHECK: fetoxa.s f3, f8 ; encoding: [0xc7,0xed,0x47,0x38]
fetoxa.s f3, f8
; CHECK: fetoxa.d f6, f9 ; encoding: [0xc7,0xed,0xc7,0x69]
fetoxa.d f6, f9
; CHECK: fetoxm1a.s f8, f15 ; encoding: [0xc7,0xed,0x48,0x8f]
fetoxm1a.s f8, f15
; CHECK: fetoxm1a.d f11, f0 ; encoding: [0xc7,0xed,0xc8,0xb0]
fetoxm1a.d f11, f0
; CHECK: ftwotoxa.s f13, f6 ; encoding: [0xc7,0xed,0x52,0xd6]
ftwotoxa.s f13, f6
; CHECK: ftwotoxa.d f0, f7 ; encoding: [0xc7,0xed,0xd2,0x07]
ftwotoxa.d f0, f7
; CHECK: ftentoxa.s f2, f13 ; encoding: [0xc7,0xed,0x51,0x2d]
ftentoxa.s f2, f13
; CHECK: ftentoxa.d f5, f14 ; encoding: [0xc7,0xed,0xd1,0x5e]
ftentoxa.d f5, f14
; CHECK: flogna.s f7, f4 ; encoding: [0xc7,0xed,0x4b,0x74]
flogna.s f7, f4
; CHECK: flogna.d f10, f5 ; encoding: [0xc7,0xed,0xcb,0xa5]
flogna.d f10, f5
; CHECK: flognp1a.s f12, f11 ; encoding: [0xc7,0xed,0x4c,0xcb]
flognp1a.s f12, f11
; CHECK: flognp1a.d f15, f12 ; encoding: [0xc7,0xed,0xcc,0xfc]
flognp1a.d f15, f12
; CHECK: flog2a.s f1, f2 ; encoding: [0xc7,0xed,0x4a,0x12]
flog2a.s f1, f2
; CHECK: flog2a.d f4, f3 ; encoding: [0xc7,0xed,0xca,0x43]
flog2a.d f4, f3
; CHECK: flog10a.s f6, f9 ; encoding: [0xc7,0xed,0x49,0x69]
flog10a.s f6, f9
; CHECK: flog10a.d f9, f10 ; encoding: [0xc7,0xed,0xc9,0x9a]
flog10a.d f9, f10
; CHECK: fsincosa.s f1, f2, f3 ; encoding: [0xc7,0xec,0x61,0x23]
fsincosa.s f1, f2, f3
; CHECK: fsincosa.d f15, f0, f8 ; encoding: [0xc7,0xec,0xef,0x08]
fsincosa.d f15, f0, f8
