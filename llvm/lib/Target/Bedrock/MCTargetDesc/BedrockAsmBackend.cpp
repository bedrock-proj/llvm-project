//===-- BedrockAsmBackend.cpp - Bedrock assembler backend -----------------===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//

#include "BedrockFixupKinds.h"
#include "MCTargetDesc/BedrockMCTargetDesc.h"
#include "llvm/ADT/StringSwitch.h"
#include "llvm/BinaryFormat/BedrockForms.h"
#include "llvm/BinaryFormat/ELF.h"
#include "llvm/MC/MCAsmBackend.h"
#include "llvm/MC/MCAssembler.h"
#include "llvm/MC/MCObjectWriter.h"
#include "llvm/MC/MCSubtargetInfo.h"
#include "llvm/MC/MCValue.h"
#include "llvm/Support/Alignment.h"
#include "llvm/Support/Endian.h"

using namespace llvm;

namespace {

bool isRelaxableLocalTransferFixup(MCFixupKind Kind) {
  return Kind == Bedrock::fixup_bedrock_brdisp16_local ||
         Kind == Bedrock::fixup_bedrock_call16_local;
}

bool isLocalTransferFixup(MCFixupKind Kind) {
  return Kind == Bedrock::fixup_bedrock_brdisp8_local ||
         isRelaxableLocalTransferFixup(Kind) ||
         Kind == Bedrock::fixup_bedrock_pcrel8_local ||
         Kind == Bedrock::fixup_bedrock_pcrel16_local ||
         Kind == Bedrock::fixup_bedrock_pcrel32_local;
}

/// The form of a transfer with a 16-bit displacement that can grow, and the
/// bits of its opcode.
std::optional<std::pair<BedrockISA::Form, uint64_t>>
getRelaxableTransfer(unsigned Opcode, ArrayRef<MCOperand> Operands) {
  using BedrockISA::Form;
  // RAW_EXPR, one fixup (offset, fixup type, expression), then the bytes.
  if (Opcode != Bedrock::RAW_EXPR || Operands.size() != 9 ||
      !Operands[0].isImm() || Operands[0].getImm() != 1 ||
      !Operands[2].isImm())
    return std::nullopt;
  unsigned Type = Operands[2].getImm();
  bool IsCall = Type == Bedrock::fixup_bedrock_call16 ||
                Type == Bedrock::fixup_bedrock_call16_local;
  if (!IsCall && Type != Bedrock::fixup_bedrock_brdisp16 &&
      Type != Bedrock::fixup_bedrock_brdisp16_local)
    return std::nullopt;

  SmallVector<uint8_t, 5> Bytes;
  for (const MCOperand &Op : Operands.drop_front(4)) {
    if (!Op.isImm())
      return std::nullopt;
    Bytes.push_back(Op.getImm());
  }
  for (Form F : IsCall ? ArrayRef({Form::CALL_rel, Form::CALLcc_rel})
                       : ArrayRef({Form::JMP_rel, Form::Jcc_rel})) {
    std::optional<uint64_t> Bits = BedrockISA::matchForm(F, Bytes);
    if (Bits &&
        BedrockISA::extractField(BedrockISA::getPattern(F), *Bits, 'z') == 0 &&
        Operands[1].isImm() &&
        Operands[1].getImm() == BedrockISA::getOpcodeBytes(F))
      return std::make_pair(F, *Bits);
  }
  return std::nullopt;
}

class BedrockAsmBackend : public MCAsmBackend {
public:
  BedrockAsmBackend() : MCAsmBackend(llvm::endianness::little) {}
  ~BedrockAsmBackend() override = default;

  std::optional<MCFixupKind> getFixupKind(StringRef Name) const override {
    unsigned Type = StringSwitch<unsigned>(Name)
#define ELF_RELOC(X, Y) .Case(#X, Y)
#include "llvm/BinaryFormat/ELFRelocs/Bedrock.def"
#undef ELF_RELOC
                        .Default(-1u);
    if (Type != -1u)
      return static_cast<MCFixupKind>(FirstLiteralRelocationKind + Type);
    return MCAsmBackend::getFixupKind(Name);
  }

  MCFixupKindInfo getFixupKindInfo(MCFixupKind Kind) const override {
    static const MCFixupKindInfo Infos[Bedrock::NumTargetFixupKinds] = {
        {"fixup_bedrock_imm32", 0, 32, 0},
        {"fixup_bedrock_disp32", 0, 32, 0},
        {"fixup_bedrock_pcrel16", 0, 16, 0},
        {"fixup_bedrock_pcrel32", 0, 32, 0},
        {"fixup_bedrock_brdisp16", 0, 16, 0},
        {"fixup_bedrock_brdisp32", 0, 32, 0},
        {"fixup_bedrock_call16", 0, 16, 0},
        {"fixup_bedrock_call32", 0, 32, 0},
        {"fixup_bedrock_brdisp8_local", 0, 8, 0},
        {"fixup_bedrock_brdisp16_local", 0, 16, 0},
        {"fixup_bedrock_call16_local", 0, 16, 0},
        {"fixup_bedrock_pcrel8_local", 0, 8, 0},
        {"fixup_bedrock_pcrel16_local", 0, 16, 0},
        {"fixup_bedrock_pcrel32_local", 0, 32, 0},
        {"fixup_bedrock_pcrel64", 0, 64, 0},
        {"fixup_bedrock_gotpcrel32", 0, 32, 0},
        {"fixup_bedrock_gotpcrel64", 0, 64, 0},
        {"fixup_bedrock_plt32", 0, 32, 0},
        {"fixup_bedrock_plt64", 0, 64, 0},
        {"fixup_bedrock_tls_offset32", 0, 32, 0},
        {"fixup_bedrock_tls_offset64", 0, 64, 0},
        {"fixup_bedrock_tlsdesc_gotpcrel32", 0, 32, 0},
        {"fixup_bedrock_tlsdesc_gotpcrel64", 0, 64, 0},
        {"fixup_bedrock_tlsdesc_call", 0, 0, 0},
    };

    if (Kind < FirstTargetFixupKind)
      return MCAsmBackend::getFixupKindInfo(Kind);

    assert(unsigned(Kind - FirstTargetFixupKind) <
               Bedrock::NumTargetFixupKinds &&
           "invalid Bedrock fixup kind");
    return Infos[Kind - FirstTargetFixupKind];
  }

  void applyFixup(const MCFragment &F, const MCFixup &Fixup,
                  const MCValue &Target, uint8_t *Data, uint64_t Value,
                  bool IsResolved) override {
    // Preserve symbolic control transfers so the linker can select the
    // instruction width and rewrite the final displacement after relaxation.
    if (IsResolved &&
        (Fixup.getKind() == Bedrock::fixup_bedrock_brdisp16 ||
         Fixup.getKind() == Bedrock::fixup_bedrock_brdisp32 ||
         Fixup.getKind() == Bedrock::fixup_bedrock_call16 ||
         Fixup.getKind() == Bedrock::fixup_bedrock_call32 ||
         isLocalTransferFixup(Fixup.getKind())) &&
        Target.getAddSym())
      IsResolved = false;
    maybeAddReloc(F, Fixup, Target, Value, IsResolved);

    if (!Value)
      return;

    MCFixupKindInfo Info = getFixupKindInfo(Fixup.getKind());
    Value <<= Info.TargetOffset;

    unsigned NumBytes = alignTo(Info.TargetSize + Info.TargetOffset, 8) / 8;
    for (unsigned I = 0; I != NumBytes; ++I)
      Data[I] |= uint8_t((Value >> (I * 8)) & 0xff);
  }

  bool mayNeedRelaxation(unsigned Opcode, ArrayRef<MCOperand> Operands,
                         const MCSubtargetInfo &STI) const override {
    return getRelaxableTransfer(Opcode, Operands).has_value();
  }

  bool fixupNeedsRelaxation(const MCFixup &Fixup,
                            uint64_t Value) const override {
    assert((Fixup.getKind() == Bedrock::fixup_bedrock_brdisp16 ||
            Fixup.getKind() == Bedrock::fixup_bedrock_call16 ||
            isRelaxableLocalTransferFixup(Fixup.getKind())) &&
           "unexpected relaxable Bedrock fixup");
    return !isInt<16>(static_cast<int64_t>(Value));
  }

  bool fixupNeedsRelaxationAdvanced(const MCFragment &F,
                                    const MCFixup &Fixup,
                                    const MCValue &Target, uint64_t Value,
                                    bool Resolved) const override {
    if (isRelaxableLocalTransferFixup(Fixup.getKind())) {
      const MCSymbol *Symbol = Target.getAddSym();
      if (Symbol && !Target.getSubSym() && Symbol->isInSection() &&
          &Symbol->getSection() == F.getParent()) {
        int64_t Displacement =
            static_cast<int64_t>(Asm->getSymbolOffset(*Symbol)) -
            static_cast<int64_t>(Asm->getFragmentOffset(F) +
                                 Fixup.getOffset()) +
            Target.getConstant();
        return !isInt<16>(Displacement);
      }
    }
    if (!Resolved)
      return true;
    return fixupNeedsRelaxation(Fixup, Value);
  }

  void relaxInstruction(MCInst &Inst,
                        const MCSubtargetInfo &STI) const override {
    auto Transfer = getRelaxableTransfer(Inst.getOpcode(), Inst.getOperands());
    assert(Transfer && "unexpected relaxable Bedrock instruction");
    auto [Form, Bits] = *Transfer;
    StringRef Pattern = BedrockISA::getPattern(Form);
    bool IsCall = Form == BedrockISA::Form::CALL_rel ||
                  Form == BedrockISA::Form::CALLcc_rel;
    auto Bytes = BedrockISA::encodeForm(
        Form,
        {{'c', BedrockISA::extractField(Pattern, Bits, 'c')}, {'z', 1}},
        {0, 0, 0, 0});

    const MCExpr *Expr = Inst.getOperand(3).getExpr();
    Inst.clear();
    Inst.setOpcode(Bedrock::RAW_EXPR);
    Inst.addOperand(MCOperand::createImm(1));
    Inst.addOperand(MCOperand::createImm(BedrockISA::getOpcodeBytes(Form)));
    Inst.addOperand(MCOperand::createImm(
        IsCall ? Bedrock::fixup_bedrock_call32
               : Bedrock::fixup_bedrock_brdisp32));
    Inst.addOperand(MCOperand::createExpr(Expr));
    for (uint8_t Byte : Bytes)
      Inst.addOperand(MCOperand::createImm(Byte));
  }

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

MCAsmBackend *llvm::createBedrockAsmBackend(const Target &T,
                                            const MCSubtargetInfo &STI,
                                            const MCRegisterInfo &MRI,
                                            const MCTargetOptions &Options) {
  return new BedrockAsmBackend();
}
