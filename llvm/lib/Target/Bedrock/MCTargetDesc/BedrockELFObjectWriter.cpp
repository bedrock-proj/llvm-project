//===-- BedrockELFObjectWriter.cpp - Bedrock ELF writer -------------------===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//

#include "MCTargetDesc/BedrockBaseInfo.h"
#include "MCTargetDesc/BedrockFixupKinds.h"
#include "MCTargetDesc/BedrockMCTargetDesc.h"
#include "llvm/BinaryFormat/ELF.h"
#include "llvm/MC/MCELFObjectWriter.h"
#include "llvm/MC/MCSection.h"
#include "llvm/MC/MCSymbol.h"
#include "llvm/MC/MCValue.h"
#include "llvm/ADT/Twine.h"

using namespace llvm;

namespace {

class BedrockELFObjectWriter : public MCELFObjectTargetWriter {
public:
  explicit BedrockELFObjectWriter(uint8_t OSABI)
      : MCELFObjectTargetWriter(/*Is64Bit=*/true, OSABI, ELF::EM_BEDROCK,
                                /*HasRelocationAddend=*/true) {}

  uint16_t getEPhEntSize() const override { return sizeof(ELF::Elf64_Phdr); }
  bool usesGnuIFuncOSABI() const override { return false; }

protected:
  bool needsRelocateWithSymbol(const MCValue &Target,
                               unsigned Type) const override {
    // The linker changes the length of calls and jumps. An offset from the
    // start of a code section would then be wrong, and a symbol moves along.
    const MCSymbol *Symbol = Target.getAddSym();
    // A GOT slot, a PLT entry and a size belong to the symbol itself.
    switch (Type) {
    case ELF::R_BEDROCK_GOT64:
    case ELF::R_BEDROCK_GOTPCREL32S:
    case ELF::R_BEDROCK_GOTPCREL64:
    case ELF::R_BEDROCK_PLT16S:
    case ELF::R_BEDROCK_PLT19S:
    case ELF::R_BEDROCK_PLT32S:
    case ELF::R_BEDROCK_PLT64:
    case ELF::R_BEDROCK_PLTPCREL32S:
    case ELF::R_BEDROCK_SIZE32:
    case ELF::R_BEDROCK_SIZE64:
      return true;
    }
    return !Symbol || !Symbol->isInSection() || Symbol->getSection().isText();
  }

  unsigned getRelocType(const MCFixup &Fixup, const MCValue &Target,
                        bool IsPCRel) const override {
    if (mc::isRelocation(Fixup.getKind()))
      return Fixup.getKind();
    if (unsigned Type = Target.getSpecifier()) {
      // The emitter has looked at the field of an instruction.
      const unsigned Bits = Fixup.getKind() == FK_Data_1   ? 8
                            : Fixup.getKind() == FK_Data_2 ? 16
                            : Fixup.getKind() == FK_Data_4 ? 32
                            : Fixup.getKind() == FK_Data_8 ? 64
                                                           : 0;
      if (Bits && !BedrockII::canRelocate(Type, BedrockII::Data, Bits))
        BedrockMC::reportMisplaced(getContext(), Fixup.getLoc(), Type);
      return Type;
    }
    switch (static_cast<unsigned>(Fixup.getKind())) {
    case FK_Data_1:
      return ELF::R_BEDROCK_ABS8;
    case FK_Data_2:
      return ELF::R_BEDROCK_ABS16;
    case FK_Data_4:
      return IsPCRel ? ELF::R_BEDROCK_PCREL32S : ELF::R_BEDROCK_ABS32S;
    case FK_Data_8:
      return IsPCRel ? ELF::R_BEDROCK_PCREL64 : ELF::R_BEDROCK_ABS64;
#define FIXUP(NAME, BITS, RELOCATION)                                          \
  case Bedrock::fixup_bedrock_##NAME:                                          \
    return ELF::R_BEDROCK_##RELOCATION;
      BEDROCK_FIXUPS(FIXUP)
#undef FIXUP
    default:
      reportError(Fixup.getLoc(), "no relocation has this field");
      return ELF::R_BEDROCK_NONE;
    }
  }
};

} // end anonymous namespace

std::unique_ptr<MCObjectTargetWriter>
llvm::createBedrockELFObjectWriter(uint8_t OSABI) {
  return std::make_unique<BedrockELFObjectWriter>(OSABI);
}
