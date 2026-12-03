//===-- BedrockAsmBackend.cpp - Bedrock assembler backend -----------------===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//
//
// The object format, the relocations and the fixups that they resolve come
// from the Bedrock ELF ABI, which this backend does not take yet.
//
//===----------------------------------------------------------------------===//

#include "BedrockMCTargetDesc.h"
#include "llvm/BinaryFormat/ELF.h"
#include "llvm/MC/MCAsmBackend.h"
#include "llvm/MC/MCELFObjectWriter.h"
#include "llvm/MC/MCObjectWriter.h"
#include "llvm/MC/MCSubtargetInfo.h"
#include "llvm/Support/ErrorHandling.h"

using namespace llvm;

namespace {

// The assembler keeps an object writer even when it writes assembly. It picks
// no relocation, and no object file is written (createBedrockELFStreamer).
class BedrockELFObjectWriter : public MCELFObjectTargetWriter {
public:
  BedrockELFObjectWriter()
      : MCELFObjectTargetWriter(/*Is64Bit=*/true, ELF::ELFOSABI_NONE,
                                ELF::EM_NONE, /*HasRelocationAddend=*/true) {}

  unsigned getRelocType(const MCFixup &, const MCValue &,
                        bool) const override {
    report_fatal_error("the Bedrock target has no relocation until it takes "
                       "the Bedrock ELF ABI");
  }
};

class BedrockAsmBackend : public MCAsmBackend {
public:
  BedrockAsmBackend() : MCAsmBackend(llvm::endianness::little) {}

  std::unique_ptr<MCObjectTargetWriter>
  createObjectTargetWriter() const override {
    return std::make_unique<BedrockELFObjectWriter>();
  }

  void applyFixup(const MCFragment &, const MCFixup &, const MCValue &,
                  uint8_t *, uint64_t, bool) override {
    report_fatal_error("the Bedrock target resolves no fixup until it takes "
                       "the Bedrock ELF ABI");
  }

  bool writeNopData(raw_ostream &OS, uint64_t Count,
                    const MCSubtargetInfo *STI) const override {
    return Count == 0;
  }
};

} // end anonymous namespace

MCStreamer *llvm::createBedrockELFStreamer(
    const Triple &T, MCContext &Ctx, std::unique_ptr<MCAsmBackend> &&TAB,
    std::unique_ptr<MCObjectWriter> &&OW,
    std::unique_ptr<MCCodeEmitter> &&Emitter) {
  report_fatal_error("the Bedrock target writes no object file until it takes "
                     "the Bedrock ELF ABI");
}

MCAsmBackend *llvm::createBedrockAsmBackend(const Target &T,
                                            const MCSubtargetInfo &STI,
                                            const MCRegisterInfo &MRI,
                                            const MCTargetOptions &Options) {
  return new BedrockAsmBackend();
}
