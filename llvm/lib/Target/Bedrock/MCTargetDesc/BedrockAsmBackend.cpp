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
#include "llvm/BinaryFormat/Dwarf.h"
#include "llvm/MC/MCAssembler.h"
#include "llvm/MC/MCELFObjectWriter.h"
#include "llvm/MC/MCContext.h"
#include "llvm/MC/MCInst.h"
#include "llvm/MC/MCObjectWriter.h"
#include "llvm/MC/MCSection.h"
#include "llvm/MC/MCSymbol.h"
#include "llvm/MC/MCValue.h"
#include "llvm/Support/LEB128.h"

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

  bool relaxAlign(MCFragment &F, unsigned &Size) override;
  bool relaxDwarfLineAddr(MCFragment &F) const override;
  bool relaxDwarfCFA(MCFragment &F) const override;
  std::pair<bool, bool> relaxLEB128(MCFragment &F,
                                    int64_t &Value) const override;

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

private:
  bool isDistanceFixed(const MCSymbol *Symbol, const MCFragment &F);
  bool addDifference(const MCFragment &F, const MCFixup &Fixup,
                     const MCValue &Target, uint64_t &Value);

  /// A symbol at the start of the fragment that isDistanceFixed looks at.
  MCSymbol *Here = nullptr;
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

/// If the linker cannot change the distance from a symbol to a fragment.
bool BedrockAsmBackend::isDistanceFixed(const MCSymbol *Symbol,
                                        const MCFragment &F) {
  if (!F.getParent()->isLinkerRelaxable())
    return true;
  if (!Here)
    Here = getContext().createTempSymbol();
  Here->setFragment(const_cast<MCFragment *>(&F));
  MCValue Difference;
  MCExpr::evaluateSymbolicAdd(Asm, false, MCValue::get(Symbol),
                              MCValue::get(nullptr, Here), Difference);
  return !Difference.getSubSym();
}

/// The relocations of the difference of two symbols. Returns true if the value
/// is already known.
bool BedrockAsmBackend::addDifference(const MCFragment &F, const MCFixup &Fixup,
                                      const MCValue &Target, uint64_t &Value) {
  const MCSymbol &A = *Target.getAddSym(), &B = *Target.getSubSym();
  const MCSection &Section = *F.getParent();
  const unsigned Field = Fixup.getKind();
  if (Target.getSpecifier()) {
    getContext().reportError(Fixup.getLoc(),
                             "a difference cannot have a notation");
    return false;
  }
  if (A.isInSection() && B.isInSection() && &A.getSection() == &B.getSection() &&
      (!A.getSection().isLinkerRelaxable() ||
       Section.getName().ends_with(".dwo")))
    return true;

  // The distance from the field itself is one relocation.
  if (!B.isInSection() ||
      ((Field == FK_Data_4 || Field == FK_Data_8) &&
       &B.getSection() == &Section && isDistanceFixed(&B, F))) {
    maybeAddReloc(F, Fixup, Target, Value, /*IsResolved=*/false);
    return false;
  }

  unsigned Add, Sub;
  switch (Field) {
  case FK_Data_1:
    Add = ELF::R_BEDROCK_ADD8;
    Sub = ELF::R_BEDROCK_SUB8;
    break;
  case FK_Data_2:
    Add = ELF::R_BEDROCK_ADD16;
    Sub = ELF::R_BEDROCK_SUB16;
    break;
  case FK_Data_4:
    Add = ELF::R_BEDROCK_ADD32;
    Sub = ELF::R_BEDROCK_SUB32;
    break;
  case FK_Data_8:
    Add = ELF::R_BEDROCK_ADD64;
    Sub = ELF::R_BEDROCK_SUB64;
    break;
  case FK_Data_leb128:
    Add = ELF::R_BEDROCK_SET_ULEB128;
    Sub = ELF::R_BEDROCK_SUB_ULEB128;
    break;
  default:
    getContext().reportError(
        Fixup.getLoc(), "the linker can change this difference, and no "
                        "relocation of an instruction holds it");
    return false;
  }
  uint64_t Ignored;
  Asm->getWriter().recordRelocation(
      F, MCFixup::create(Fixup.getOffset(), nullptr, Add),
      MCValue::get(&A, nullptr, Target.getConstant()), Ignored);
  Asm->getWriter().recordRelocation(
      F, MCFixup::create(Fixup.getOffset(), nullptr, Sub), MCValue::get(&B),
      Ignored);
  Value = 0;
  return false;
}

/// If a shorter form has the relocation of this field in a narrower one.
static bool canLinkerShorten(const MCFixup &Fixup) {
  if (!Fixup.isLinkerRelaxable())
    return false;
  switch (static_cast<unsigned>(Fixup.getKind())) {
  case Bedrock::fixup_bedrock_brdisp16:
  case Bedrock::fixup_bedrock_brdisp32:
  case Bedrock::fixup_bedrock_call32:
    return true;
  default:
    return false;
  }
}

void BedrockAsmBackend::applyFixup(const MCFragment &F, const MCFixup &Fixup,
                                   const MCValue &Target, uint8_t *Data,
                                   uint64_t Value, bool IsResolved) {
  // The linker changes the length of calls and jumps. It has to see everything
  // that depends on a distance in code.
  if (Target.getSpecifier() ||
      (Fixup.isPCRel() && Target.getAddSym() && F.getParent()->isText()))
    IsResolved = false;
  if (Target.getAddSym() && Target.getSubSym())
    IsResolved = addDifference(F, Fixup, Target, Value);
  else
    maybeAddReloc(F, Fixup, Target, Value, IsResolved);
  if (canLinkerShorten(Fixup)) {
    uint64_t Ignored;
    Asm->getWriter().recordRelocation(
        F,
        MCFixup::create(Fixup.getOffset(), nullptr, ELF::R_BEDROCK_RELAX),
        MCValue::get(nullptr), Ignored);
  }
  // relaxLEB128 already gave the field its value.
  if (mc::isRelocation(Fixup.getKind()) || Fixup.getKind() == FK_Data_leb128)
    return;

  unsigned Bits = getFixupKindInfo(Fixup.getKind()).TargetSize;
  if (IsResolved && Bits < 64 && !isIntN(Bits, Value) && !isUIntN(Bits, Value))
    getContext().reportError(Fixup.getLoc(), "the value does not fit");
  // This field is in the opcode, where the most significant bit is first.
  if (Fixup.getKind() == Bedrock::fixup_bedrock_call19) {
    Data[0] |= (Value >> 16) & 7;
    Data[1] = Value >> 8;
    Data[2] = Value;
    return;
  }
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
  // The text gives the size, or the relocation and with it the size.
  if (Target.getSpecifier() ||
      F.getInst().getFlags() & BedrockII::ExactTarget)
    return false;
  // Nothing is known about the place of a symbol in another section. The linker
  // takes the shorter form if it can.
  return !Resolved ||
         !isIntN(getFixupKindInfo(Fixup.getKind()).TargetSize, Value);
}

void BedrockAsmBackend::relaxInstruction(MCInst &Inst,
                                         const MCSubtargetInfo &STI) const {
  BedrockMC::setRelativeForm(Inst, getWiderForm(Inst.getOpcode())->Opcode);
}

/// In a section that the linker shortens, the linker also makes the alignments.
/// It removes the padding that it does not need.
bool BedrockAsmBackend::relaxAlign(MCFragment &F, unsigned &Size) {
  MCSection &Section = *F.getParent();
  if (!Section.isLinkerRelaxable() || F.getAlignment() < 2)
    return false;
  Size = F.getAlignment().value() - 1;
  F.setVarFixups(
      {MCFixup::create(0, MCConstantExpr::create(Size, getContext()),
                       FirstLiteralRelocationKind + ELF::R_BEDROCK_ALIGN)});
  F.setLinkerRelaxable();
  Section.setFirstLinkerRelaxable(
      std::min(Section.firstLinkerRelaxable(), F.getLayoutOrder()));
  return true;
}

/// A line of the line table whose address the linker can change.
bool BedrockAsmBackend::relaxDwarfLineAddr(MCFragment &F) const {
  const MCExpr &Distance = F.getDwarfAddrDelta();
  int64_t LineDelta = F.getDwarfLineDelta(), Value;
  if (Distance.evaluateAsAbsolute(Value, *Asm))
    return false;
  if (!Distance.evaluateKnownAbsolute(Value, *Asm))
    llvm_unreachable("the distance of two lines is not known");

  SmallVector<char> Data;
  raw_svector_ostream OS(Data);
  const bool IsEnd = LineDelta == INT64_MAX;
  if (!IsEnd) {
    OS << uint8_t(dwarf::DW_LNS_advance_line);
    encodeSLEB128(LineDelta, OS);
  }
  // DW_LNS_fixed_advance_pc has a field of 16 bits.
  unsigned Bytes = 2;
  if (isUInt<16>(Value)) {
    OS << uint8_t(dwarf::DW_LNS_fixed_advance_pc);
  } else {
    Bytes = 8;
    OS << uint8_t(dwarf::DW_LNS_extended_op) << uint8_t(Bytes + 1)
       << uint8_t(dwarf::DW_LNE_set_address);
  }
  const unsigned Offset = OS.tell();
  OS.write_zeros(Bytes);
  if (IsEnd)
    OS << uint8_t(dwarf::DW_LNS_extended_op) << uint8_t(1)
       << uint8_t(dwarf::DW_LNE_end_sequence);
  else
    OS << uint8_t(dwarf::DW_LNS_copy);

  // The address is the first symbol of the difference.
  const MCExpr *Field =
      Bytes == 2 ? &Distance : cast<MCBinaryExpr>(Distance).getLHS();
  F.setVarContents(Data);
  F.setVarFixups(
      {MCFixup::create(Offset, Field, MCFixup::getDataKindForSize(Bytes))});
  return true;
}

/// An advance of the frame table whose distance the linker can change.
bool BedrockAsmBackend::relaxDwarfCFA(MCFragment &F) const {
  const MCExpr &Distance = F.getDwarfAddrDelta();
  int64_t Value;
  if (Distance.evaluateAsAbsolute(Value, *Asm))
    return false;
  if (!Distance.evaluateKnownAbsolute(Value, *Asm))
    llvm_unreachable("the distance of two frame rows is not known");
  if (Value == 0) {
    F.clearVarContents();
    F.clearVarFixups();
    return true;
  }

  SmallVector<char, 5> Data;
  unsigned Set, Sub;
  if (isUInt<6>(Value)) {
    Data = {char(dwarf::DW_CFA_advance_loc)};
    Set = ELF::R_BEDROCK_SET6;
    Sub = ELF::R_BEDROCK_SUB6;
  } else if (isUInt<8>(Value)) {
    Data = {char(dwarf::DW_CFA_advance_loc1), 0};
    Set = ELF::R_BEDROCK_SET8;
    Sub = ELF::R_BEDROCK_SUB8;
  } else if (isUInt<16>(Value)) {
    Data = {char(dwarf::DW_CFA_advance_loc2), 0, 0};
    Set = ELF::R_BEDROCK_SET16;
    Sub = ELF::R_BEDROCK_SUB16;
  } else {
    assert(isUInt<32>(Value) && "a function is longer than 4 GiB");
    Data = {char(dwarf::DW_CFA_advance_loc4), 0, 0, 0, 0};
    Set = ELF::R_BEDROCK_SET32;
    Sub = ELF::R_BEDROCK_SUB32;
  }
  const unsigned Offset = Data.size() == 1 ? 0 : 1;
  const auto &Difference = cast<MCBinaryExpr>(Distance);
  F.setVarContents(Data);
  F.setVarFixups({MCFixup::create(Offset, Difference.getLHS(), Set),
                  MCFixup::create(Offset, Difference.getRHS(), Sub)});
  return true;
}

/// A ULEB128 difference has the length that it needs before the linker shortens
/// the code.
std::pair<bool, bool> BedrockAsmBackend::relaxLEB128(MCFragment &F,
                                                     int64_t &Value) const {
  if (F.isLEBSigned())
    return {false, false};
  const MCExpr &Difference = F.getLEBValue();
  F.setVarFixups({MCFixup::create(0, &Difference, FK_Data_leb128)});
  return {Difference.evaluateKnownAbsolute(Value, *Asm), false};
}

MCAsmBackend *llvm::createBedrockAsmBackend(const Target &T,
                                            const MCSubtargetInfo &STI,
                                            const MCRegisterInfo &MRI,
                                            const MCTargetOptions &Options) {
  return new BedrockAsmBackend();
}
