//===-- BedrockAsmBackend.cpp - Bedrock assembler backend -----------------===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//

#include "MCTargetDesc/BedrockBaseInfo.h"
#include "MCTargetDesc/BedrockFixupKinds.h"
#include "MCTargetDesc/BedrockMCTargetDesc.h"
#include "llvm/ADT/StringSwitch.h"
#include "llvm/BinaryFormat/ELF.h"
#include "llvm/MC/MCAsmBackend.h"
#include "llvm/MC/MCAssembler.h"
#include "llvm/MC/MCELFObjectWriter.h"
#include "llvm/MC/MCContext.h"
#include "llvm/MC/MCInst.h"
#include "llvm/MC/MCObjectWriter.h"
#include "llvm/MC/MCSection.h"
#include "llvm/MC/MCSymbol.h"
#include "llvm/MC/MCValue.h"

using namespace llvm;

namespace {

class BedrockAsmBackend : public MCAsmBackend {
public:
  BedrockAsmBackend() : MCAsmBackend(llvm::endianness::little) {}

  std::optional<MCFixupKind> getFixupKind(StringRef Name) const override;
  MCFixupKindInfo getFixupKindInfo(MCFixupKind Fixup) const override;
  void applyFixup(const MCFragment &F, const MCFixup &Fixup,
                  const MCValue &Target, uint8_t *Data, uint64_t Value,
                  bool IsResolved) override;

  bool mayNeedRelaxation(unsigned Opcode, ArrayRef<MCOperand> Operands,
                         const MCSubtargetInfo &STI) const override;
  bool fixupNeedsRelaxationAdvanced(const MCFragment &F, const MCFixup &Fixup,
                                    const MCValue &Target, uint64_t Value,
                                    bool Resolved) const override;
  void relaxInstruction(MCInst &Inst,
                        const MCSubtargetInfo &STI) const override;

  std::unique_ptr<MCObjectTargetWriter>
  createObjectTargetWriter() const override {
    return createBedrockELFObjectWriter(ELF::ELFOSABI_NONE);
  }

  bool writeNopData(raw_ostream &OS, uint64_t Count,
                    const MCSubtargetInfo *STI) const override {
    uint8_t Nop = BedrockISA::encodeForm(BedrockISA::Form::NOP_none, {})[0];
    while (Count--)
      OS << char(Nop);
    return true;
  }
};

} // end anonymous namespace

std::optional<MCFixupKind>
BedrockAsmBackend::getFixupKind(StringRef Name) const {
  unsigned Type = StringSwitch<unsigned>(Name)
#define ELF_RELOC(X, Y) .Case(#X, Y)
#include "llvm/BinaryFormat/ELFRelocs/Bedrock.def"
#undef ELF_RELOC
                      .Default(-1u);
  if (Type != -1u)
    return static_cast<MCFixupKind>(FirstLiteralRelocationKind + Type);
  return MCAsmBackend::getFixupKind(Name);
}

MCFixupKindInfo BedrockAsmBackend::getFixupKindInfo(MCFixupKind Fixup) const {
  static const MCFixupKindInfo Infos[] = {
#define FIXUP(NAME, BITS, RELOCATION) {"fixup_bedrock_" #NAME, 0, BITS, 0},
      BEDROCK_FIXUPS(FIXUP)
#undef FIXUP
  };
  if (mc::isRelocation(Fixup))
    return {};
  if (Fixup < FirstTargetFixupKind)
    return MCAsmBackend::getFixupKindInfo(Fixup);
  return Infos[Fixup - FirstTargetFixupKind];
}

void BedrockAsmBackend::applyFixup(const MCFragment &F, const MCFixup &Fixup,
                                   const MCValue &Target, uint8_t *Data,
                                   uint64_t Value, bool IsResolved) {
  // The linker changes the length of calls and jumps. It has to see everything
  // that depends on a distance in code.
  if (Fixup.isPCRel() && Target.getAddSym() && F.getParent()->isText())
    IsResolved = false;
  maybeAddReloc(F, Fixup, Target, Value, IsResolved);
  if (mc::isRelocation(Fixup.getKind()))
    return;

  unsigned Bits = getFixupKindInfo(Fixup.getKind()).TargetSize;
  if (IsResolved && Bits < 64 && !isIntN(Bits, Value) && !isUIntN(Bits, Value))
    getContext().reportError(Fixup.getLoc(), "the value does not fit");
  for (unsigned I = 0; I != Bits / 8; ++I)
    Data[I] = Value >> (8 * I);
}

/// The next wider form of a relative instruction.
static std::optional<BedrockMC::RelativeForm> getWiderForm(unsigned Opcode) {
  ArrayRef<BedrockMC::RelativeForm> Forms = BedrockMC::getRelativeForms(Opcode);
  while (!Forms.empty() && Forms.front().Opcode != Opcode)
    Forms = Forms.drop_front();
  if (Forms.size() < 2)
    return std::nullopt;
  return Forms[1];
}

bool BedrockAsmBackend::mayNeedRelaxation(unsigned Opcode,
                                          ArrayRef<MCOperand> Operands,
                                          const MCSubtargetInfo &STI) const {
  return getWiderForm(Opcode) && Operands.back().isExpr();
}

bool BedrockAsmBackend::fixupNeedsRelaxationAdvanced(const MCFragment &F,
                                                     const MCFixup &Fixup,
                                                     const MCValue &Target,
                                                     uint64_t Value,
                                                     bool Resolved) const {
  // The text gives the size.
  if (F.getInst().getFlags() & BedrockII::ExactTarget)
    return false;
  // Nothing is known about the place of a symbol in another section. The linker
  // takes the shorter form if it can.
  return !Resolved ||
         !isIntN(getFixupKindInfo(Fixup.getKind()).TargetSize, Value);
}

void BedrockAsmBackend::relaxInstruction(MCInst &Inst,
                                         const MCSubtargetInfo &STI) const {
  Inst.setOpcode(getWiderForm(Inst.getOpcode())->Opcode);
}

MCAsmBackend *llvm::createBedrockAsmBackend(const Target &T,
                                            const MCSubtargetInfo &STI,
                                            const MCRegisterInfo &MRI,
                                            const MCTargetOptions &Options) {
  return new BedrockAsmBackend();
}
