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

// The name, the bits, and the ELF relocation. A field that is relative to PC
// counts from the first byte of the instruction, so the value of its fixup has
// the offset of the field in the instruction.
#define BEDROCK_FIXUPS(FIXUP)                                                  \
  FIXUP(imm32, 32, IMM32S)                                                     \
  FIXUP(disp32, 32, DISP32S)                                                   \
  FIXUP(pcrel8, 8, PCREL8S)                                                    \
  FIXUP(pcrel16, 16, PCREL16S)                                                 \
  FIXUP(pcrel32, 32, PCREL32S)                                                 \
  FIXUP(pcrel64, 64, PCREL64)                                                  \
  FIXUP(brdisp8, 8, BRDISP8S)                                                  \
  FIXUP(brdisp16, 16, BRDISP16S)                                               \
  FIXUP(brdisp32, 32, BRDISP32S)                                               \
  FIXUP(call16, 16, CALL16S)                                                   \
  FIXUP(call19, 19, CALL19S)                                                   \
  FIXUP(call32, 32, CALL32S)                                                   \
  FIXUP(gotpcrel32, 32, GOTPCREL32S)                                           \
  FIXUP(gotpcrel64, 64, GOTPCREL64)                                            \
  FIXUP(plt32, 32, PLT32S)                                                     \
  FIXUP(plt64, 64, PLT64)                                                      \
  FIXUP(tls_offset32, 32, TLS_OFFSET32S)                                       \
  FIXUP(tls_offset64, 64, TLS_OFFSET64)                                        \
  FIXUP(tlsdesc_gotpcrel32, 32, TLSDESC_GOTPCREL32S)                           \
  FIXUP(tlsdesc_gotpcrel64, 64, TLSDESC_GOTPCREL64)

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
