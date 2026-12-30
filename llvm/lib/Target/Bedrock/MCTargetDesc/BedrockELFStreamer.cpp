//===-- BedrockELFStreamer.cpp - Bedrock object files -------------===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//
//
// Marks an object with the extensions that it uses and needs, as the program
// properties of the ELF ABI give them.
//
//===----------------------------------------------------------------------===//

#include "BedrockBaseInfo.h"
#include "BedrockMCTargetDesc.h"
#include "TargetInfo/BedrockTargetInfo.h"
#include "llvm/BinaryFormat/ELF.h"
#include "llvm/MC/MCAsmBackend.h"
#include "llvm/MC/MCCodeEmitter.h"
#include "llvm/MC/MCContext.h"
#include "llvm/MC/MCELFStreamer.h"
#include "llvm/MC/MCInst.h"
#include "llvm/MC/MCInstrInfo.h"
#include "llvm/MC/MCObjectWriter.h"
#include "llvm/MC/MCSectionELF.h"
#include "llvm/MC/MCSubtargetInfo.h"
#include "llvm/MC/TargetRegistry.h"

using namespace llvm;

namespace {

class BedrockELFStreamer : public MCELFStreamer {
  std::unique_ptr<MCInstrInfo> MII;
  /// The extensions of the instructions so far, as bits of the properties.
  uint32_t Used = 0;

  void addExtensions(const MCInst &Inst) {
    Used |= BedrockII::getExtensionBit(MII->get(Inst.getOpcode()));
    for (const MCOperand &Op : Inst)
      if (Op.isInst())
        addExtensions(*Op.getInst());
  }

public:
  BedrockELFStreamer(MCContext &Ctx, std::unique_ptr<MCAsmBackend> TAB,
                     std::unique_ptr<MCObjectWriter> OW,
                     std::unique_ptr<MCCodeEmitter> Emitter)
      : MCELFStreamer(Ctx, std::move(TAB), std::move(OW), std::move(Emitter)),
        MII(getTheBedrockTarget().createMCInstrInfo()) {}

  void reset() override {
    Used = 0;
    MCELFStreamer::reset();
  }

  void emitInstruction(const MCInst &Inst,
                       const MCSubtargetInfo &STI) override {
    addExtensions(Inst);
    MCELFStreamer::emitInstruction(Inst, STI);
  }

  void emitProperties();
};

class BedrockTargetELFStreamer : public MCTargetStreamer {
public:
  BedrockTargetELFStreamer(MCStreamer &S) : MCTargetStreamer(S) {}
  void finish() override {
    static_cast<BedrockELFStreamer &>(Streamer).emitProperties();
  }
};

} // end anonymous namespace

/// The extensions that the options of the file give to all of its code. Code
/// that uses another one checks for it when it runs.
static uint32_t getFileExtensions(const MCSubtargetInfo &STI) {
  uint32_t Bits = ELF::GNU_PROPERTY_BEDROCK_ISA_1_FP;
  for (auto [Feature, Bit] :
       {std::pair(Bedrock::FeatureFPTRANSA,
                  ELF::GNU_PROPERTY_BEDROCK_ISA_1_FPTRANSA),
        std::pair(Bedrock::FeatureVECTOR,
                  ELF::GNU_PROPERTY_BEDROCK_ISA_1_VECTOR),
        std::pair(Bedrock::FeatureVECTORFP,
                  ELF::GNU_PROPERTY_BEDROCK_ISA_1_VECTORFP),
        std::pair(Bedrock::FeatureWAIT, ELF::GNU_PROPERTY_BEDROCK_ISA_1_WAIT),
        std::pair(Bedrock::FeatureCFI, ELF::GNU_PROPERTY_BEDROCK_ISA_1_CFI)})
    if (STI.hasFeature(Feature))
      Bits |= Bit;
  return Bits;
}

void BedrockELFStreamer::emitProperties() {
  MCSection *Section = getContext().getELFSection(
      ".note.gnu.property", ELF::SHT_NOTE, ELF::SHF_ALLOC);
  // The source gives the properties itself.
  if (Section->isRegistered())
    return;

  SmallVector<std::pair<uint32_t, uint32_t>, 2> Properties;
  if (uint32_t Needed =
          Used & getFileExtensions(*getContext().getSubtargetInfo()))
    Properties.emplace_back(ELF::GNU_PROPERTY_BEDROCK_ISA_1_NEEDED, Needed);
  Properties.emplace_back(ELF::GNU_PROPERTY_BEDROCK_ISA_1_USED, Used);

  pushSection();
  switchSection(Section);
  emitValueToAlignment(Align(8));
  emitInt32(4);                      // The size of the name.
  emitInt32(16 * Properties.size()); // The size of the descriptor.
  emitInt32(ELF::NT_GNU_PROPERTY_TYPE_0);
  emitBytes(StringRef("GNU", 4));
  for (auto [Type, Data] : Properties) {
    emitInt32(Type);
    emitInt32(4); // The size of the data.
    emitInt32(Data);
    emitInt32(0); // The padding.
  }
  popSection();
}

MCStreamer *llvm::createBedrockELFStreamer(
    const Triple &, MCContext &Ctx, std::unique_ptr<MCAsmBackend> &&TAB,
    std::unique_ptr<MCObjectWriter> &&OW,
    std::unique_ptr<MCCodeEmitter> &&Emitter) {
  auto *S = new BedrockELFStreamer(Ctx, std::move(TAB), std::move(OW),
                                   std::move(Emitter));
  new BedrockTargetELFStreamer(*S);
  return S;
}
