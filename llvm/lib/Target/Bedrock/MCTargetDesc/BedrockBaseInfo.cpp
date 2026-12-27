//===-- BedrockBaseInfo.cpp - What MC and CodeGen share -------------------===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//

#include "MCTargetDesc/BedrockBaseInfo.h"
#include "MCTargetDesc/BedrockMCTargetDesc.h"
#include "llvm/ADT/StringExtras.h"
#include "llvm/ADT/StringSwitch.h"
#include "llvm/MC/MCExpr.h"
#include "llvm/MC/MCInst.h"
#include "llvm/MC/MCInstrInfo.h"
#include "llvm/MC/MCRegisterInfo.h"
#include "llvm/Support/Casting.h"

using namespace llvm;
using namespace llvm::BedrockISA;

#define GET_REGISTER_MATCHER
#include "BedrockGenAsmMatcher.inc"

MCRegister llvm::MatchBedrockRegisterName(StringRef Name) {
  return MatchRegisterName(Name);
}

unsigned BedrockII::getSpecifierBytes(unsigned Specifier) {
  switch (Specifier) {
  case S_None:
    return 0;
  case S_PCREL32:
  case S_GOTPCREL32:
  case S_PLT32:
  case S_TLS_OFFSET32:
  case S_TLSDESC32:
    return 4;
  default:
    return 8;
  }
}

static constexpr StringLiteral CondNames[] = {
    "t",  "f",  "eq",  "ne",  "ult", "uge", "mi", "pl",
    "vs", "vc", "ule", "ugt", "lt",  "ge",  "le", "gt",
};

StringRef BedrockMC::getCondName(unsigned Cond) { return CondNames[Cond]; }

std::optional<unsigned> BedrockMC::parseCondName(StringRef Name) {
  for (unsigned I = 0; I != std::size(CondNames); ++I)
    if (Name == CondNames[I])
      return I;
  return StringSwitch<std::optional<unsigned>>(Name)
      .Case("z", COND_EQ)
      .Case("nz", COND_NE)
      .Case("c", COND_ULT)
      .Case("nc", COND_UGE)
      .Case("n", COND_MI)
      .Case("nn", COND_PL)
      .Case("v", COND_VS)
      .Case("nv", COND_VC)
      .Default(std::nullopt);
}

static constexpr StringLiteral OrderNames[] = {
    "relaxed", "acquire", "release", "acqrel", "seqcst",
};

StringRef BedrockMC::getOrderName(unsigned Order) { return OrderNames[Order]; }

std::optional<unsigned> BedrockMC::parseOrderName(StringRef Name) {
  for (unsigned I = 0; I != std::size(OrderNames); ++I)
    if (Name == OrderNames[I])
      return I;
  return std::nullopt;
}

unsigned BedrockMC::getSpecifier(const MCExpr *Expr) {
  switch (Expr->getKind()) {
  case MCExpr::SymbolRef:
    return cast<MCSymbolRefExpr>(Expr)->getSpecifier();
  case MCExpr::Unary:
    return getSpecifier(cast<MCUnaryExpr>(Expr)->getSubExpr());
  case MCExpr::Binary: {
    const auto *Binary = cast<MCBinaryExpr>(Expr);
    if (unsigned Specifier = getSpecifier(Binary->getLHS()))
      return Specifier;
    return getSpecifier(Binary->getRHS());
  }
  default:
    return BedrockII::S_None;
  }
}

std::optional<BedrockMC::EncodedEA>
BedrockMC::encodeEA(const MCInst &MI, unsigned OpNo,
                    const MCRegisterInfo &MRI) {
  MCRegister Segment = MI.getOperand(OpNo + BedrockII::EASegment).getReg();
  MCRegister Base = MI.getOperand(OpNo + BedrockII::EABase).getReg();
  MCRegister Index = MI.getOperand(OpNo + BedrockII::EAIndex).getReg();
  unsigned Mode = MI.getOperand(OpNo + BedrockII::EAMode).getImm();
  const MCOperand &Disp = MI.getOperand(OpNo + BedrockII::EADisplacement);

  // The displacement needs at least these bytes.
  unsigned Bytes = BedrockII::getEADisplacementBytes(Mode);
  if (Disp.isExpr())
    Bytes = std::max(
        {Bytes, 4u, BedrockII::getSpecifierBytes(getSpecifier(Disp.getExpr()))});
  else if (int64_t Value = Disp.getImm())
    Bytes = std::max(Bytes, isInt<8>(Value)    ? 1u
                            : isInt<16>(Value) ? 2u
                            : isInt<32>(Value) ? 4u
                                               : 8u);

  char BaseClass = !Base                   ? '0'
                   : Base == Bedrock::SP ? 'S'
                   : Base == Bedrock::PC ? 'P'
                                         : 'R';
  auto GetBaseClass = [](const EAFormBits &F) {
    return isLower(F.Base) ? 'R' : F.Base;
  };

  std::optional<EncodedEA> Best;
  for (const EAFormBits &F : EAForms) {
    if ((F.Segment != 0) != Segment.isValid() || GetBaseClass(F) != BaseClass ||
        (F.Index != 0) != Index.isValid() ||
        F.Update != BedrockII::getEAUpdate(Mode))
      continue;
    unsigned FormBytes = 0;
    unsigned Selector = 0;
    if (F.hasDisplacement()) {
      // See getEAPayloadBytes for the sizes that the field selects.
      bool HasSmallSizes = F.Compact.count('d') == 2;
      FormBytes = std::max(Bytes, HasSmallSizes ? 1u : 4u);
      Selector = Log2_32(FormBytes) - (HasSmallSizes ? 0 : 2);
    }
    if (FormBytes < Bytes || (Best && Best->DisplacementBytes <= FormBytes))
      continue;
    FieldValue Fields[] = {
        {F.Segment, MRI.getEncodingValue(Segment)},
        {F.Base, MRI.getEncodingValue(Base)},
        {F.Index, MRI.getEncodingValue(Index)},
        {'d', Selector},
    };
    Best.emplace();
    Best->Field = BedrockISA::encodeEA(F.Form, Fields, Best->Descriptor);
    Best->DisplacementBytes = FormBytes;
  }
  return Best;
}

unsigned BedrockMC::getRequiredBytes(const MCInst &MI, const MCInstrInfo &MCII,
                                     const MCRegisterInfo &MRI) {
  const MCInstrDesc &Desc = MCII.get(MI.getOpcode());
  unsigned Bytes = Desc.getSize();
  for (unsigned High : {0, 1}) {
    unsigned OpNo = BedrockII::getEAOperand(Desc, High);
    if (OpNo == BedrockII::NoOperand)
      continue;
    if (auto EA = encodeEA(MI, OpNo, MRI))
      Bytes += EA->Descriptor.size() + EA->DisplacementBytes;
  }
  for (unsigned I = 0; I != BedrockII::MaxPayloads; ++I)
    Bytes += BedrockII::getPayloadBytes(Desc, I);
  return Bytes;
}

ArrayRef<BedrockMC::RelativeForm>
BedrockMC::getRelativeForms(unsigned Opcode) {
#define FORMS(...)                                                             \
  {                                                                            \
    static constexpr RelativeForm Forms[] = {__VA_ARGS__};                     \
    return Forms;                                                              \
  }
#define COMPARE_AND_JUMP(NAME)                                                 \
  case Bedrock::NAME##_I8:                                                     \
  case Bedrock::NAME##_I16:                                                    \
    FORMS({Bedrock::NAME##_I8, 8}, {Bedrock::NAME##_I16, 16})
  switch (Opcode) {
  default:
    return {};
  case Bedrock::JMP_rel_b:
  case Bedrock::JMP_rel_I16:
  case Bedrock::JMP_rel_I32:
    FORMS({Bedrock::JMP_rel_b, 8}, {Bedrock::JMP_rel_I16, 16},
          {Bedrock::JMP_rel_I32, 32})
  case Bedrock::Jcc_rel_b:
  case Bedrock::Jcc_rel_I16:
  case Bedrock::Jcc_rel_I32:
    FORMS({Bedrock::Jcc_rel_b, 8}, {Bedrock::Jcc_rel_I16, 16},
          {Bedrock::Jcc_rel_I32, 32})
  case Bedrock::CALL_rel_I16:
  case Bedrock::CALL_rel_I32:
    FORMS({Bedrock::CALL_rel_I16, 16}, {Bedrock::CALL_rel_I32, 32})
  case Bedrock::CALLcc_rel_I16:
  case Bedrock::CALLcc_rel_I32:
    FORMS({Bedrock::CALLcc_rel_I16, 16}, {Bedrock::CALLcc_rel_I32, 32})
  case Bedrock::FCALL_rel_I16:
  case Bedrock::FCALL_rel_I32:
    FORMS({Bedrock::FCALL_rel_I16, 16}, {Bedrock::FCALL_rel_I32, 32})
    COMPARE_AND_JUMP(CMPJcc_regs_B)
    COMPARE_AND_JUMP(CMPJcc_regs_W)
    COMPARE_AND_JUMP(CMPJcc_regs_L)
    COMPARE_AND_JUMP(CMPJcc_regs_Q)
    COMPARE_AND_JUMP(TESTJcc_regs_B)
    COMPARE_AND_JUMP(TESTJcc_regs_W)
    COMPARE_AND_JUMP(TESTJcc_regs_L)
    COMPARE_AND_JUMP(TESTJcc_regs_Q)
  }
#undef COMPARE_AND_JUMP
#undef FORMS
}

void BedrockMC::widenRelativeForm(MCInst &MI, unsigned Length,
                                  const MCInstrInfo &MCII,
                                  const MCRegisterInfo &MRI) {
  MCInst Wider = MI;
  for (const RelativeForm &Form : getRelativeForms(MI.getOpcode())) {
    Wider.setOpcode(Form.Opcode);
    // Only an instruction with a length can have LEN.
    if (MCII.get(Form.Opcode).getSize() >= 3 &&
        getRequiredBytes(Wider, MCII, MRI) <= Length)
      MI.setOpcode(Form.Opcode);
  }
}

bool BedrockMC::isRepeatBody(const MCInst &Body, unsigned Cond,
                             const MCInstrInfo &MCII) {
  switch (BedrockII::getRepeatBody(MCII.get(Body.getOpcode()))) {
  case BedrockII::RepeatBody::None:
    return false;
  case BedrockII::RepeatBody::REP:
    return Cond == COND_T;
  case BedrockII::RepeatBody::REPcc:
    return true;
  }
  llvm_unreachable("unknown repeat eligibility");
}

unsigned BedrockMC::getAssembledBytes(const MCInst &MI, const MCInstrInfo &MCII,
                                      const MCRegisterInfo &MRI) {
  int64_t Target = MI.getNumOperands()
                       ? MI.getOperand(MI.getNumOperands() - 1).isImm()
                             ? MI.getOperand(MI.getNumOperands() - 1).getImm()
                             : 0
                       : 0;
  for (const RelativeForm &Form : getRelativeForms(MI.getOpcode())) {
    if (!isIntN(Form.Bits, Target))
      continue;
    MCInst Narrow = MI;
    Narrow.setOpcode(Form.Opcode);
    return getRequiredBytes(Narrow, MCII, MRI);
  }

  const MCInstrDesc &Desc = MCII.get(MI.getOpcode());
  unsigned Bytes = getRequiredBytes(MI, MCII, MRI);
  for (unsigned I = 0; I != BedrockII::MaxPayloads; ++I) {
    unsigned Payload = BedrockII::getPayloadBytes(Desc, I);
    unsigned OpNo = BedrockII::getPayloadOperand(Desc, I);
    if (!Payload ||
        Desc.operands()[OpNo].OperandType == BedrockII::OPERAND_FIXED_PAYLOAD)
      continue;
    int64_t Value = MI.getOperand(OpNo).getImm();
    unsigned Least = 1;
    while (Least < Payload && !isIntN(8 * Least, Value))
      Least *= 2;
    Bytes -= Payload - Least;
  }
  return Bytes;
}

bool BedrockMC::isReservedName(StringRef Name) {
  std::string Lower = Name.lower();
#define BEDROCK_CONTROL_REGISTER(NAME, SELECTOR)                               \
  if (Name.equals_insensitive(#NAME))                                          \
    return true;
#include "llvm/BinaryFormat/BedrockGenForms.def"
  return MatchBedrockRegisterName(Lower).isValid();
}
