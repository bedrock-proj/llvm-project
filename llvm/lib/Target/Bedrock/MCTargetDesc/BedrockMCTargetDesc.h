//===-- BedrockMCTargetDesc.h - Bedrock target descriptions -----*- C++ -*-===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//

#ifndef LLVM_LIB_TARGET_BEDROCK_MCTARGETDESC_BEDROCKMCTARGETDESC_H
#define LLVM_LIB_TARGET_BEDROCK_MCTARGETDESC_BEDROCKMCTARGETDESC_H

#include "llvm/MC/MCRegister.h"
#include "llvm/Support/DataTypes.h"
#include <memory>

namespace llvm {

class MCAsmBackend;
class MCCodeEmitter;
class MCContext;
class MCInstrInfo;
class MCObjectTargetWriter;
class MCRegisterInfo;
class MCSubtargetInfo;
class MCTargetOptions;
class StringRef;
class Target;

MCCodeEmitter *createBedrockMCCodeEmitter(const MCInstrInfo &MCII,
                                          MCContext &Ctx);

MCAsmBackend *createBedrockAsmBackend(const Target &T,
                                      const MCSubtargetInfo &STI,
                                      const MCRegisterInfo &MRI,
                                      const MCTargetOptions &Options);

/// The register that a lower-case name names, or NoRegister.
MCRegister MatchBedrockRegisterName(StringRef Name);

std::unique_ptr<MCObjectTargetWriter>
createBedrockELFObjectWriter(uint8_t OSABI);

} // namespace llvm

#define GET_REGINFO_ENUM
#include "BedrockGenRegisterInfo.inc"

#define GET_INSTRINFO_ENUM
#define GET_INSTRINFO_MC_HELPER_DECLS
#include "BedrockGenInstrInfo.inc"

#define GET_SUBTARGETINFO_ENUM
#include "BedrockGenSubtargetInfo.inc"

#endif
