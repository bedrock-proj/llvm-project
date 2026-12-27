; REQUIRES: bedrock-registered-target
; RUN: llvm-mc -triple=bedrock -filetype=obj %s -o %t.o
; RUN: llvm-readobj -r %t.o | FileCheck %s --check-prefix=RELOC

; The displacement of the body is relative to the body, not to the REP.
rep r1, (add.q [pc + external], r3)
rep r1, (add.q [pc + local], r3)
local:
  ret

; RELOC: 0x6 R_BEDROCK_PCREL32S external 0x3
; RELOC: 0x10 R_BEDROCK_PCREL32S local 0x3
