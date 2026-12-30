//===-- BedrockFixupKinds.h - Bedrock fixups --------------------*- C++ -*-===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//

#ifndef LLVM_LIB_TARGET_BEDROCK_MCTARGETDESC_BEDROCKFIXUPKINDS_H
#define LLVM_LIB_TARGET_BEDROCK_MCTARGETDESC_BEDROCKFIXUPKINDS_H

#include "llvm/MC/MCFixup.h"

namespace llvm::Bedrock {

// The name, the bits, and the ELF relocation of a symbol without a notation. A
// field that is relative to PC counts from the first byte of the instruction.
// The value of its fixup thus has the offset of the field in the instruction.
#define BEDROCK_FIXUPS(FIXUP)                                                  \
  FIXUP(imm8, 8, IMM8S)                                                        \
  FIXUP(imm16, 16, IMM16S)                                                     \
  FIXUP(imm32, 32, IMM32S)                                                     \
  FIXUP(imm64, 64, IMM64)                                                      \
  FIXUP(disp8, 8, DISP8S)                                                      \
  FIXUP(disp16, 16, DISP16S)                                                   \
  FIXUP(disp32, 32, DISP32S)                                                   \
  FIXUP(disp64, 64, DISP64)                                                    \
  FIXUP(pcrel8, 8, PCREL8S)                                                    \
  FIXUP(pcrel16, 16, PCREL16S)                                                 \
  FIXUP(pcrel32, 32, PCREL32S)                                                 \
  FIXUP(pcrel64, 64, PCREL64)                                                  \
  FIXUP(brdisp8, 8, BRDISP8S)                                                  \
  FIXUP(brdisp16, 16, BRDISP16S)                                               \
  FIXUP(brdisp32, 32, BRDISP32S)                                               \
  FIXUP(call16, 16, CALL16S)                                                   \
  FIXUP(call19, 19, CALL19S)                                                   \
  FIXUP(call32, 32, CALL32S)                                                  

enum Fixups {
  fixup_bedrock_before_first = FirstTargetFixupKind - 1,
#define FIXUP(NAME, BITS, RELOCATION) fixup_bedrock_##NAME,
  BEDROCK_FIXUPS(FIXUP)
#undef FIXUP
      fixup_bedrock_end,
  NumTargetFixupKinds = fixup_bedrock_end - FirstTargetFixupKind,
};

} // namespace llvm::Bedrock

#endif // LLVM_LIB_TARGET_BEDROCK_MCTARGETDESC_BEDROCKFIXUPKINDS_H
