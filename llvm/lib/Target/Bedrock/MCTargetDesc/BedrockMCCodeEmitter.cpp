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

  /// A tuple starts at an even register, and its field is half that number.
  uint64_t getTupleField(const MCInst &MI, unsigned OpNo,
                         SmallVectorImpl<MCFixup> &,
                         const MCSubtargetInfo &) const {
    MCRegister Reg = MI.getOperand(OpNo).getReg();
    return Ctx.getRegisterInfo()->getEncodingValue(Reg) / 2;
  }

  void addFixup(const MCExpr *Expr, BedrockII::RelocationPlace Place,
                unsigned Bits, unsigned Offset,
                SmallVectorImpl<MCFixup> &Fixups) const;
  void emitField(const MCOperand &Op, BedrockII::RelocationPlace Place,
                 unsigned Bytes, SmallVectorImpl<char> &Out,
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

/// The fixup of a field, and if it is relative to PC.
static std::pair<unsigned, bool> getFixup(BedrockII::RelocationPlace Place,
                                          unsigned Bits) {
  const unsigned Width = Log2_32(Bits / 8);
  switch (Place) {
  case BedrockII::Immediate:
    return {Bedrock::fixup_bedrock_imm8 + Width, false};
  case BedrockII::PlainDisplacement:
  case BedrockII::GPRDisplacement:
  case BedrockII::SegmentDisplacement:
  case BedrockII::Address:
    return {Bedrock::fixup_bedrock_disp8 + Width, false};
  case BedrockII::PCDisplacement:
  case BedrockII::PCIndexDisplacement:
    return {Bedrock::fixup_bedrock_pcrel8 + Width, true};
  case BedrockII::Jump:
  case BedrockII::Branch:
    return {Bedrock::fixup_bedrock_brdisp8 + Width, true};
  case BedrockII::Call:
    return {Bits == 32   ? Bedrock::fixup_bedrock_call32
            : Bits == 19 ? Bedrock::fixup_bedrock_call19
                         : Bedrock::fixup_bedrock_call16,
            true};
  default:
    llvm_unreachable("an instruction has no such place");
  }
}

void BedrockMCCodeEmitter::addFixup(const MCExpr *Expr,
                                    BedrockII::RelocationPlace Place,
                                    unsigned Bits, unsigned Offset,
                                    SmallVectorImpl<MCFixup> &Fixups) const {
  if (unsigned Type = BedrockMC::getSpecifier(Expr);
      Type && !BedrockII::canRelocate(Type, Place, Bits))
    BedrockMC::reportMisplaced(Ctx, Expr->getLoc(), Type);
  auto [Fixup, IsPCRel] = getFixup(Place, Bits);
  if (IsPCRel)
    Expr = MCBinaryExpr::createAdd(Expr, MCConstantExpr::create(Offset, Ctx),
                                   Ctx, Expr->getLoc());
  Fixups.push_back(MCFixup::create(Offset, Expr, Fixup, IsPCRel));
}

void BedrockMCCodeEmitter::emitField(const MCOperand &Op,
                                     BedrockII::RelocationPlace Place,
                                     unsigned Bytes, SmallVectorImpl<char> &Out,
                                     SmallVectorImpl<MCFixup> &Fixups) const {
  uint64_t Value = 0;
  if (Op.isImm())
    Value = Op.getImm();
  else
    addFixup(Op.getExpr(), Place, 8 * Bytes, Out.size(), Fixups);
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
    const bool HasIndex = MI.getOperand(OpNo + BedrockII::EAIndex).getReg();
    const bool HasSegmentOrIndex =
        HasIndex || MI.getOperand(OpNo + BedrockII::EASegment).getReg();
    emitField(MI.getOperand(OpNo + BedrockII::EADisplacement),
              Base == Bedrock::PC   ? (HasIndex ? BedrockII::PCIndexDisplacement
                                                : BedrockII::PCDisplacement)
              : HasSegmentOrIndex   ? BedrockII::SegmentDisplacement
              : !Base               ? BedrockII::Address
              : Base == Bedrock::SP ? BedrockII::PlainDisplacement
                                    : BedrockII::GPRDisplacement,
              EA.DisplacementBytes, Out, Fixups);
  }
  bool IsRelative = !BedrockMC::getRelativeForms(MI.getOpcode()).empty();
  const BedrockII::RelocationPlace TargetPlace =
      Desc.isCall()                                    ? BedrockII::Call
      : is_contained({Bedrock::JMP_rel_b, Bedrock::JMP_rel_I16,
                      Bedrock::JMP_rel_I32},
                     MI.getOpcode())                   ? BedrockII::Jump
                                                       : BedrockII::Branch;
  // The shortest transfers hold the target in the last bits of the header. The
  // fixup is at the byte with its first bit.
  if (IsRelative && BedrockII::getPayloadOperand(Desc, 0) == BedrockII::NoOperand &&
      MI.end()[-1].isExpr()) {
    const bool IsCall = Desc.isCall();
    addFixup(MI.end()[-1].getExpr(), TargetPlace, IsCall ? 19 : 8,
             Out.size() - (IsCall ? 3 : 1), Fixups);
  }
  for (unsigned I = 0; I != BedrockII::MaxPayloads; ++I) {
    unsigned OpNo = BedrockII::getPayloadOperand(Desc, I);
    if (OpNo == BedrockII::NoOperand)
      continue;
    // The target is the last operand.
    bool IsTarget = IsRelative && OpNo == MI.getNumOperands() - 1;
    bool IsDisplacement = Desc.operands()[OpNo].OperandType ==
                          BedrockII::OPERAND_ELEMENT_DISPLACEMENT;
    const BedrockII::RelocationPlace Place =
        IsDisplacement ? BedrockII::PlainDisplacement
        : IsTarget     ? TargetPlace
                       : BedrockII::Immediate;
    emitField(MI.getOperand(OpNo), Place, BedrockII::getPayloadBytes(Desc, I),
              Out, Fixups);
  }

  // The linker may shorten a transfer to a symbol, but not one that compares.
  // The text can fix the length, and the assembler knows the distance to a
  // temporary symbol. A short jump counts too: its longer form can replace it
  // after the section has its alignments, which then need the linker.
  if ((Desc.isCall() || MI.getOpcode() == Bedrock::JMP_rel_b ||
       MI.getOpcode() == Bedrock::Jcc_rel_b ||
       MI.getOpcode() == Bedrock::JMP_rel_I16 ||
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
