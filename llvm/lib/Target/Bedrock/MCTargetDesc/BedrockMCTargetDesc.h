//===-- BedrockMCTargetDesc.h - Bedrock Target Descriptions -----*- C++ -*-===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//

#ifndef LLVM_LIB_TARGET_BEDROCK_MCTARGETDESC_BEDROCKMCTARGETDESC_H
#define LLVM_LIB_TARGET_BEDROCK_MCTARGETDESC_BEDROCKMCTARGETDESC_H

#include "llvm/MC/MCInstrDesc.h"
#include <memory>

namespace llvm {
class MCAsmBackend;
class MCCodeEmitter;
class MCContext;
class MCInstrInfo;
class MCObjectWriter;
class MCRegisterInfo;
class MCStreamer;
class MCSubtargetInfo;
class MCTargetOptions;
class Target;
class Triple;

MCStreamer *createBedrockELFStreamer(const Triple &T, MCContext &Ctx,
                                     std::unique_ptr<MCAsmBackend> &&TAB,
                                     std::unique_ptr<MCObjectWriter> &&OW,
                                     std::unique_ptr<MCCodeEmitter> &&Emitter);

MCCodeEmitter *createBedrockMCCodeEmitter(const MCInstrInfo &MCII,
                                          MCContext &Ctx);

MCAsmBackend *createBedrockAsmBackend(const Target &T,
                                      const MCSubtargetInfo &STI,
                                      const MCRegisterInfo &MRI,
                                      const MCTargetOptions &Options);

namespace Bedrock {
// The OperandType of the operands that BedrockClasses.td defines.
enum OperandType : unsigned {
  OPERAND_FIXED = MCOI::OPERAND_FIRST_TARGET,
  OPERAND_IMMEDIATE,
  OPERAND_PAYLOAD,
  OPERAND_EA,
  OPERAND_BODY,
};
} // namespace Bedrock
} // namespace llvm

#define GET_REGINFO_ENUM
#include "BedrockGenRegisterInfo.inc"

#define GET_INSTRINFO_ENUM
#include "BedrockGenInstrInfo.inc"

#define GET_SUBTARGETINFO_ENUM
#include "BedrockGenSubtargetInfo.inc"

#endif // LLVM_LIB_TARGET_BEDROCK_MCTARGETDESC_BEDROCKMCTARGETDESC_H
