//===-- BedrockMCCodeEmitter.cpp - Encode a Bedrock MCInst ----------------===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//

#include "MCTargetDesc/BedrockBaseInfo.h"
#include "MCTargetDesc/BedrockFixupKinds.h"
#include "MCTargetDesc/BedrockMCTargetDesc.h"
#include "llvm/MC/MCCodeEmitter.h"
#include "llvm/MC/MCContext.h"
#include "llvm/MC/MCExpr.h"
#include "llvm/MC/MCInst.h"
#include "llvm/MC/MCInstrInfo.h"
#include "llvm/MC/MCRegisterInfo.h"
#include "llvm/MC/MCSymbol.h"
#include "llvm/MC/MCValue.h"

using namespace llvm;

namespace {

class BedrockMCCodeEmitter : public MCCodeEmitter {
  const MCInstrInfo &MCII;
  MCContext &Ctx;

  /// What a field after the header is for, which gives its relocation.
  enum class FieldUse {
    Immediate,
    Address,
    Displacement,
    PCDisplacement,
    Branch,
    Call,
  };

public:
  BedrockMCCodeEmitter(const MCInstrInfo &MCII, MCContext &Ctx)
      : MCII(MCII), Ctx(Ctx) {}

  void encodeInstruction(const MCInst &MI, SmallVectorImpl<char> &CB,
                         SmallVectorImpl<MCFixup> &Fixups,
                         const MCSubtargetInfo &STI) const override;

private:
  // Generated.
  uint64_t getBinaryCodeForInstr(const MCInst &MI,
                                 SmallVectorImpl<MCFixup> &Fixups,
                                 const MCSubtargetInfo &STI) const;

  uint64_t getMachineOpValue(const MCInst &MI, const MCOperand &Op,
                             SmallVectorImpl<MCFixup> &Fixups,
                             const MCSubtargetInfo &STI) const;
  uint64_t getEAField(const MCInst &MI, unsigned OpNo,
                      SmallVectorImpl<MCFixup> &Fixups,
                      const MCSubtargetInfo &STI) const;

  std::pair<unsigned, bool> getFixup(FieldUse Use, unsigned Bytes,
                                     unsigned Specifier) const;
  void emitField(const MCOperand &Op, FieldUse Use, unsigned Bytes,
                 SmallVectorImpl<char> &Out,
                 SmallVectorImpl<MCFixup> &Fixups) const;
};

} // end anonymous namespace

uint64_t
BedrockMCCodeEmitter::getMachineOpValue(const MCInst &MI, const MCOperand &Op,
                                        SmallVectorImpl<MCFixup> &Fixups,
                                        const MCSubtargetInfo &STI) const {
  if (Op.isReg())
    return Ctx.getRegisterInfo()->getEncodingValue(Op.getReg());
  // An operand with an expression has a payload, which is not in the header.
  return Op.isImm() ? Op.getImm() : 0;
}

uint64_t BedrockMCCodeEmitter::getEAField(const MCInst &MI, unsigned OpNo,
                                          SmallVectorImpl<MCFixup> &Fixups,
                                          const MCSubtargetInfo &STI) const {
  auto EA = BedrockMC::encodeEA(MI, OpNo, *Ctx.getRegisterInfo());
  if (EA)
    return EA->Field;
  Ctx.reportError(MI.getLoc(), "no addressing mode has these parts");
  return 0;
}

/// The fixup of a symbol, and if it is relative to PC.
std::pair<unsigned, bool>
BedrockMCCodeEmitter::getFixup(FieldUse Use, unsigned Bytes,
                               unsigned Specifier) const {
  switch (Specifier) {
  case BedrockII::S_PCREL32:
    return {Bedrock::fixup_bedrock_pcrel32, true};
  case BedrockII::S_PCREL64:
    return {Bedrock::fixup_bedrock_pcrel64, true};
  case BedrockII::S_GOTPCREL32:
    return {Bedrock::fixup_bedrock_gotpcrel32, true};
  case BedrockII::S_GOTPCREL64:
    return {Bedrock::fixup_bedrock_gotpcrel64, true};
  case BedrockII::S_PLT32:
    return {Bedrock::fixup_bedrock_plt32, true};
  case BedrockII::S_PLT64:
    return {Bedrock::fixup_bedrock_plt64, true};
  case BedrockII::S_TLS_OFFSET32:
    return {Bedrock::fixup_bedrock_tls_offset32, false};
  case BedrockII::S_TLS_OFFSET64:
    return {Bedrock::fixup_bedrock_tls_offset64, false};
  case BedrockII::S_TLSDESC32:
    return {Bedrock::fixup_bedrock_tlsdesc_gotpcrel32, true};
  case BedrockII::S_TLSDESC64:
    return {Bedrock::fixup_bedrock_tlsdesc_gotpcrel64, true};
  default:
    break;
  }

  switch (Use) {
  case FieldUse::Immediate:
    if (Bytes == 4)
      return {Bedrock::fixup_bedrock_imm32, false};
    break;
  case FieldUse::Displacement:
    if (Bytes == 4)
      return {Bedrock::fixup_bedrock_disp32, false};
    break;
  case FieldUse::Address:
    break;
  case FieldUse::PCDisplacement:
    return {Bytes == 8   ? Bedrock::fixup_bedrock_pcrel64
            : Bytes == 4 ? Bedrock::fixup_bedrock_pcrel32
            : Bytes == 2 ? Bedrock::fixup_bedrock_pcrel16
                         : Bedrock::fixup_bedrock_pcrel8,
            true};
  case FieldUse::Branch:
    return {Bytes == 4   ? Bedrock::fixup_bedrock_brdisp32
            : Bytes == 2 ? Bedrock::fixup_bedrock_brdisp16
                         : Bedrock::fixup_bedrock_brdisp8,
            true};
  case FieldUse::Call:
    return {Bytes == 4 ? Bedrock::fixup_bedrock_call32
                       : Bedrock::fixup_bedrock_call16,
            true};
  }
  return {Bytes == 8   ? FK_Data_8
          : Bytes == 4 ? FK_Data_4
          : Bytes == 2 ? FK_Data_2
                       : FK_Data_1,
          false};
}

void BedrockMCCodeEmitter::emitField(const MCOperand &Op, FieldUse Use,
                                     unsigned Bytes, SmallVectorImpl<char> &Out,
                                     SmallVectorImpl<MCFixup> &Fixups) const {
  uint64_t Value = 0;
  if (Op.isImm()) {
    Value = Op.getImm();
  } else {
    const MCExpr *Expr = Op.getExpr();
    auto [Fixup, IsPCRel] =
        getFixup(Use, Bytes, BedrockMC::getSpecifier(Expr));
    if (IsPCRel)
      Expr = MCBinaryExpr::createAdd(
          Expr, MCConstantExpr::create(Out.size(), Ctx), Ctx);
    Fixups.push_back(MCFixup::create(Out.size(), Expr, Fixup, IsPCRel));
  }
  for (unsigned I = 0; I != Bytes; ++I)
    Out.push_back(Value >> (8 * I));
}

void BedrockMCCodeEmitter::encodeInstruction(const MCInst &MI,
                                             SmallVectorImpl<char> &CB,
                                             SmallVectorImpl<MCFixup> &Fixups,
                                             const MCSubtargetInfo &STI) const {
  const MCInstrDesc &Desc = MCII.get(MI.getOpcode());
  if (Desc.isPseudo())
    reportUnsupportedInst(MI);
  const MCRegisterInfo &MRI = *Ctx.getRegisterInfo();
  const unsigned HeaderBytes = Desc.getSize();
  uint64_t Header = getBinaryCodeForInstr(MI, Fixups, STI);

  SmallVector<char, BedrockISA::MaxInstructionBytes> Out;
  for (unsigned I = HeaderBytes; I; --I)
    Out.push_back(Header >> (8 * (I - 1)));

  // The descriptors of both EAs, the payloads of both, then the payloads of
  // the instruction.
  SmallVector<std::pair<unsigned, BedrockMC::EncodedEA>, 2> EAs;
  for (unsigned High : {0, 1}) {
    unsigned OpNo = BedrockII::getEAOperand(Desc, High);
    if (OpNo == BedrockII::NoOperand)
      continue;
    auto EA = BedrockMC::encodeEA(MI, OpNo, MRI);
    if (!EA)
      return; // getEAField has reported it.
    Out.append(EA->Descriptor.begin(), EA->Descriptor.end());
    EAs.emplace_back(OpNo, *EA);
  }
  for (const auto &[OpNo, EA] : EAs) {
    if (!EA.DisplacementBytes)
      continue;
    MCRegister Base = MI.getOperand(OpNo + BedrockII::EABase).getReg();
    bool IsAbsolute =
        !Base && !MI.getOperand(OpNo + BedrockII::EASegment).getReg();
    emitField(MI.getOperand(OpNo + BedrockII::EADisplacement),
              Base == Bedrock::PC ? FieldUse::PCDisplacement
              : IsAbsolute        ? FieldUse::Address
                                  : FieldUse::Displacement,
              EA.DisplacementBytes, Out, Fixups);
  }
  bool IsRelative = !BedrockMC::getRelativeForms(MI.getOpcode()).empty();
  // The shortest transfers hold the target in the last bits of the header. The
  // fixup is at the byte with its first bit.
  if (IsRelative && BedrockII::getPayloadOperand(Desc, 0) == BedrockII::NoOperand &&
      MI.end()[-1].isExpr()) {
    const bool IsCall = Desc.isCall();
    const unsigned Offset = Out.size() - (IsCall ? 3 : 1);
    Fixups.push_back(MCFixup::create(
        Offset,
        MCBinaryExpr::createAdd(MI.end()[-1].getExpr(),
                                MCConstantExpr::create(Offset, Ctx), Ctx),
        IsCall ? Bedrock::fixup_bedrock_call19 : Bedrock::fixup_bedrock_brdisp8,
        /*PCRel=*/true));
  }
  for (unsigned I = 0; I != BedrockII::MaxPayloads; ++I) {
    unsigned OpNo = BedrockII::getPayloadOperand(Desc, I);
    if (OpNo == BedrockII::NoOperand)
      continue;
    // The target is the last operand.
    bool IsTarget = IsRelative && OpNo == MI.getNumOperands() - 1;
    bool IsDisplacement = Desc.operands()[OpNo].OperandType ==
                          BedrockII::OPERAND_ELEMENT_DISPLACEMENT;
    FieldUse Use = IsDisplacement  ? FieldUse::Displacement
                   : !IsTarget     ? FieldUse::Immediate
                   : Desc.isCall() ? FieldUse::Call
                                   : FieldUse::Branch;
    emitField(MI.getOperand(OpNo), Use, BedrockII::getPayloadBytes(Desc, I),
              Out, Fixups);
  }

  // The linker may shorten a transfer to a symbol, but not one that compares.
  // The text can fix the length, and the assembler knows the distance to a
  // temporary symbol.
  if ((Desc.isCall() || MI.getOpcode() == Bedrock::JMP_rel_I16 ||
       MI.getOpcode() == Bedrock::JMP_rel_I32 ||
       MI.getOpcode() == Bedrock::Jcc_rel_I16 ||
       MI.getOpcode() == Bedrock::Jcc_rel_I32) &&
      IsRelative && MI.end()[-1].isExpr() &&
      !(MI.getFlags() & (BedrockII::LengthMask | BedrockII::ExactTarget))) {
    MCValue Target;
    if (MI.end()[-1].getExpr()->evaluateAsRelocatable(Target, nullptr) &&
        Target.getAddSym() && !Target.getAddSym()->isTemporary())
      Fixups.back().setLinkerRelaxable();
  }

  // The length that LEN gives.
  if (unsigned Length = MI.getFlags() & BedrockII::LengthMask) {
    if (Out.size() > Length)
      Ctx.reportError(MI.getLoc(), "the instruction is longer than its LEN");
    Out.resize(std::max<size_t>(Out.size(), Length));
  }
  if (Out.size() > BedrockISA::MaxInstructionBytes) {
    Ctx.reportError(MI.getLoc(), "the instruction is longer than 17 bytes");
    return;
  }
  if (BedrockII::isExtended(Desc))
    Out[0] |= (Out.size() - 3) << 2;
  CB.append(Out.begin(), Out.end());

  // The body of a repeat is the instruction after it.
  if (MI.getOpcode() != Bedrock::REPcc_reg)
    return;
  SmallVector<char, BedrockISA::MaxInstructionBytes> Body;
  const size_t FirstFixup = Fixups.size();
  encodeInstruction(*MI.getOperand(BedrockMC::RepeatedBody).getInst(), Body,
                    Fixups, STI);
  for (MCFixup &Fixup : drop_begin(Fixups, FirstFixup))
    Fixup.setOffset(Fixup.getOffset() + Out.size());
  CB.append(Body.begin(), Body.end());
}

MCCodeEmitter *llvm::createBedrockMCCodeEmitter(const MCInstrInfo &MCII,
                                                MCContext &Ctx) {
  return new BedrockMCCodeEmitter(MCII, Ctx);
}

#include "BedrockGenMCCodeEmitter.inc"
