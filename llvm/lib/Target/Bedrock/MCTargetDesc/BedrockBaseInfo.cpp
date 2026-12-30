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

static constexpr StringLiteral FloatCondNames[] = {
    "f",  "gt",  "eq",  "ge",  "lt",  "lg", "le",  "or",
    "un", "ugt", "ueq", "uge", "ult", "ne", "ule", "t",
};

StringRef BedrockMC::getFloatCondName(unsigned Cond) {
  return FloatCondNames[Cond];
}

std::optional<unsigned> BedrockMC::parseFloatCondName(StringRef Name) {
  for (unsigned I = 0; I != std::size(FloatCondNames); ++I)
    if (Name == FloatCondNames[I])
      return I;
  return std::nullopt;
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
  const unsigned ExactBytes =
      BedrockII::isEADisplacementExact(Mode) ? Bytes : 0;
  if (Disp.isExpr() && ExactBytes)
    Bytes = std::max(
        Bytes, BedrockII::getSpecifierBytes(getSpecifier(Disp.getExpr())));
  else if (Disp.isExpr())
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
    if (FormBytes < Bytes || (ExactBytes && FormBytes != ExactBytes) ||
        (Best && Best->DisplacementBytes <= FormBytes))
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
#define SHORT_JUMP(NAME)                                                 \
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
  case Bedrock::CALL_rel19:
  case Bedrock::CALL_rel:
    FORMS({Bedrock::CALL_rel19, 19}, {Bedrock::CALL_rel, 32})
  case Bedrock::CALLcc_rel_I16:
  case Bedrock::CALLcc_rel_I32:
    FORMS({Bedrock::CALLcc_rel_I16, 16}, {Bedrock::CALLcc_rel_I32, 32})
  case Bedrock::FCALL_rel_I16:
  case Bedrock::FCALL_rel_I32:
    FORMS({Bedrock::FCALL_rel_I16, 16}, {Bedrock::FCALL_rel_I32, 32})
  case Bedrock::PCALL_rel_I16:
  case Bedrock::PCALL_rel_I32:
    FORMS({Bedrock::PCALL_rel_I16, 16}, {Bedrock::PCALL_rel_I32, 32})
  case Bedrock::FPCALL_rel_I16:
  case Bedrock::FPCALL_rel_I32:
    FORMS({Bedrock::FPCALL_rel_I16, 16}, {Bedrock::FPCALL_rel_I32, 32})
    SHORT_JUMP(DJcc_rel_B)
    SHORT_JUMP(DJcc_rel_W)
    SHORT_JUMP(DJcc_rel_L)
    SHORT_JUMP(DJcc_rel_Q)
    SHORT_JUMP(IJcc_rel_B)
    SHORT_JUMP(IJcc_rel_W)
    SHORT_JUMP(IJcc_rel_L)
    SHORT_JUMP(IJcc_rel_Q)
    SHORT_JUMP(PLOOP_rel_B)
    SHORT_JUMP(PLOOP_rel_W)
    SHORT_JUMP(PLOOP_rel_L)
    SHORT_JUMP(PLOOP_rel_Q)
#define FAR_BRANCH(NAME)                                                       \
  case Bedrock::NAME:                                                          \
    FORMS({Bedrock::NAME, 32})
    FAR_BRANCH(BPANY_rel)
    FAR_BRANCH(BPNONE_rel)
    FAR_BRANCH(BPALL_rel_B)
    FAR_BRANCH(BPALL_rel_W)
    FAR_BRANCH(BPALL_rel_L)
    FAR_BRANCH(BPALL_rel_Q)
#undef FAR_BRANCH
    SHORT_JUMP(CMPJcc_regs_B)
    SHORT_JUMP(CMPJcc_regs_W)
    SHORT_JUMP(CMPJcc_regs_L)
    SHORT_JUMP(CMPJcc_regs_Q)
#define SHORT_IMMEDIATE_JUMPS(NAME)                                            \
  SHORT_JUMP(NAME##_I8)                                                        \
  SHORT_JUMP(NAME##_I16)                                                       \
  SHORT_JUMP(NAME##_I32)                                                       \
  SHORT_JUMP(NAME##_I64)
    SHORT_IMMEDIATE_JUMPS(CMPJcc_imm_reg_B)
    SHORT_IMMEDIATE_JUMPS(CMPJcc_imm_reg_W)
    SHORT_IMMEDIATE_JUMPS(CMPJcc_imm_reg_L)
    SHORT_IMMEDIATE_JUMPS(CMPJcc_imm_reg_Q)
    SHORT_JUMP(TESTJcc_regs_bw_B)
    SHORT_JUMP(TESTJcc_regs_bw_W)
    SHORT_JUMP(TESTJcc_regs_L)
    SHORT_JUMP(TESTJcc_regs_Q)
  case Bedrock::TESTJcc_reg_L:
    FORMS({Bedrock::TESTJcc_reg_L, 8}, {Bedrock::TESTJcc_regs_L_I16, 16})
  case Bedrock::TESTJcc_reg_Q:
    FORMS({Bedrock::TESTJcc_reg_Q, 8}, {Bedrock::TESTJcc_regs_Q_I16, 16})
  }
#undef SHORT_IMMEDIATE_JUMPS
#undef SHORT_JUMP
#undef FORMS
}

void BedrockMC::setRelativeForm(MCInst &Inst, unsigned Opcode) {
  // The shortest TESTJcc names its register once, before the target.
  const unsigned From = Inst.getOpcode();
  if (From != Opcode &&
      (From == Bedrock::TESTJcc_reg_L || From == Bedrock::TESTJcc_reg_Q))
    Inst.insert(std::prev(Inst.end()), MCOperand(Inst.end()[-2]));
  Inst.setOpcode(Opcode);
}

/// Names the register of a TESTJcc once if the shortest form can encode it.
static void nameRegisterOnce(MCInst &Inst) {
  unsigned Opcode;
  switch (Inst.getOpcode()) {
  default:
    return;
  case Bedrock::TESTJcc_regs_L_I8:
  case Bedrock::TESTJcc_regs_L_I16:
    Opcode = Bedrock::TESTJcc_reg_L;
    break;
  case Bedrock::TESTJcc_regs_Q_I8:
  case Bedrock::TESTJcc_regs_Q_I16:
    Opcode = Bedrock::TESTJcc_reg_Q;
    break;
  }
  const int64_t Cond = Inst.getOperand(0).getImm();
  if ((Cond != BedrockMC::COND_EQ && Cond != BedrockMC::COND_NE) ||
      Inst.getOperand(1).getReg() != Inst.getOperand(2).getReg())
    return;
  Inst.erase(std::prev(Inst.end(), 2));
  Inst.setOpcode(Opcode);
}

void BedrockMC::takeNarrowestTarget(MCInst &Inst, const MCInstrInfo &MCII) {
  nameRegisterOnce(Inst);
  ArrayRef<RelativeForm> Forms = getRelativeForms(Inst.getOpcode());
  if (Forms.empty())
    return;
  const MCOperand &Target = Inst.end()[-1];
  if (Target.isImm()) {
    const bool IsExtended = BedrockII::isExtended(MCII.get(Inst.getOpcode()));
    for (const RelativeForm &Form : Forms)
      if (isIntN(Form.Bits, Target.getImm()) &&
          (!IsExtended || BedrockII::isExtended(MCII.get(Form.Opcode))))
        return setRelativeForm(Inst, Form.Opcode);
    return;
  }
  unsigned Bits =
      8 * BedrockII::getSpecifierBytes(getSpecifier(Target.getExpr()));
  for (const RelativeForm &Form : Forms)
    if (Form.Bits >= Bits)
      return setRelativeForm(Inst, Form.Opcode);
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

unsigned BedrockMC::getLeastPayloadBytes(unsigned Opcode,
                                         const MCInstrInfo &MCII) {
  for (const RelativeForm &Form : getRelativeForms(Opcode))
    if (BedrockII::getPayloadBytes(MCII.get(Form.Opcode), 0))
      return Form.Bits / 8;
  switch (Opcode) {
  case Bedrock::ADD_sp_imm_I16:
  case Bedrock::ADD_sp_imm_I32:
  case Bedrock::SUB_sp_imm_I16:
  case Bedrock::SUB_sp_imm_I32:
  case Bedrock::INVASID_imm16:
  case Bedrock::RDPMC_imm16_reg:
  case Bedrock::TRACE_imm16:
    return 2;
  default:
    return 1;
  }
}

static std::optional<unsigned> parsePairName(StringRef Name, StringRef Prefix) {
  unsigned Number;
  if (Name.size() != Prefix.size() + 1 ||
      !Name.consume_front_insensitive(Prefix) ||
      Name.getAsInteger(10, Number) || Number > 7)
    return std::nullopt;
  return Number;
}

std::optional<unsigned> BedrockMC::parseGPRPairName(StringRef Name) {
  return parsePairName(Name, "pair");
}

std::optional<unsigned> BedrockMC::parseFPRPairName(StringRef Name) {
  return parsePairName(Name, "fpair");
}

const fltSemantics &BedrockMC::getFloatFormat(unsigned Bits) {
  switch (Bits) {
  case 16:
    return APFloat::IEEEhalf();
  case 32:
    return APFloat::IEEEsingle();
  case 64:
    return APFloat::IEEEdouble();
  }
  llvm_unreachable("no floating-point format has this size");
}

uint64_t BedrockMC::widenFloat(uint64_t Value, unsigned FromBits,
                               unsigned ToBits) {
  if (FromBits == ToBits)
    return Value;
  const fltSemantics &To = getFloatFormat(ToBits);
  APFloat Number(getFloatFormat(FromBits), APInt(FromBits, Value));
  if (Number.isNaN()) {
    // A conversion of APFloat would make a signaling NaN quiet.
    unsigned FromFraction =
        APFloat::semanticsPrecision(getFloatFormat(FromBits)) - 1;
    unsigned ToFraction = APFloat::semanticsPrecision(To) - 1;
    uint64_t Infinity = APFloat::getInf(To, Number.isNegative())
                            .bitcastToAPInt()
                            .getZExtValue();
    return Infinity | (Value & maskTrailingOnes<uint64_t>(FromFraction))
                          << (ToFraction - FromFraction);
  }
  bool LosesInfo;
  Number.convert(To, APFloat::rmNearestTiesToEven, &LosesInfo);
  return Number.bitcastToAPInt().getZExtValue();
}

std::optional<uint64_t> BedrockMC::narrowFloat(uint64_t Value,
                                               unsigned FromBits,
                                               unsigned ToBits) {
  if (FromBits == ToBits)
    return Value;
  if (FromBits < ToBits)
    return std::nullopt;
  const fltSemantics &To = getFloatFormat(ToBits);
  APFloat Number(getFloatFormat(FromBits), APInt(FromBits, Value));
  uint64_t Narrow;
  if (Number.isNaN()) {
    unsigned FromFraction =
        APFloat::semanticsPrecision(Number.getSemantics()) - 1;
    unsigned ToFraction = APFloat::semanticsPrecision(To) - 1;
    Narrow = APFloat::getInf(To, Number.isNegative())
                 .bitcastToAPInt()
                 .getZExtValue() |
             (Value & maskTrailingOnes<uint64_t>(FromFraction)) >>
                 (FromFraction - ToFraction);
  } else {
    bool LosesInfo;
    Number.convert(To, APFloat::rmNearestTiesToEven, &LosesInfo);
    Narrow = Number.bitcastToAPInt().getZExtValue();
  }
  if (widenFloat(Narrow, ToBits, FromBits) != Value)
    return std::nullopt;
  return Narrow;
}

bool BedrockMC::isReservedName(StringRef Name) {
  std::string Lower = Name.lower();
#define BEDROCK_CONTROL_REGISTER(NAME, SELECTOR)                               \
  if (Name.equals_insensitive(#NAME))                                          \
    return true;
#include "llvm/BinaryFormat/BedrockGenForms.def"
  return parseGPRPairName(Name) || parseFPRPairName(Name) ||
         MatchBedrockRegisterName(Lower).isValid();
}
