//===-- BedrockAsmParser.cpp - Bedrock assembly parser --------------------===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//

#include "MCTargetDesc/BedrockFixupKinds.h"
#include "MCTargetDesc/BedrockMCEncoding.h"
#include "MCTargetDesc/BedrockMCTargetDesc.h"
#include "TargetInfo/BedrockTargetInfo.h"
#include "llvm/ADT/APFloat.h"
#include "llvm/ADT/APInt.h"
#include "llvm/ADT/StringSwitch.h"
#include "llvm/MC/MCContext.h"
#include "llvm/MC/MCExpr.h"
#include "llvm/MC/MCInst.h"
#include "llvm/MC/MCInstrInfo.h"
#include "llvm/MC/MCParser/AsmLexer.h"
#include "llvm/MC/MCParser/MCParsedAsmOperand.h"
#include "llvm/MC/MCParser/MCTargetAsmParser.h"
#include "llvm/MC/MCStreamer.h"
#include "llvm/MC/MCSubtargetInfo.h"
#include "llvm/MC/TargetRegistry.h"
#include "llvm/Support/Casting.h"
#include "llvm/Support/Compiler.h"
#include "llvm/Support/ErrorHandling.h"
#include "llvm/Support/MathExtras.h"
#include <string>

using namespace llvm;

#define DEBUG_TYPE "bedrock-asm-parser"

static MCRegister MatchRegisterName(StringRef Name);

namespace {

class BedrockAsmParser : public MCTargetAsmParser {
  MCAsmParser &Parser;
#define GET_ASSEMBLER_HEADER
#include "BedrockGenAsmMatcher.inc"

  bool matchAndEmitInstruction(SMLoc IDLoc, unsigned &Opcode,
                               OperandVector &Operands, MCStreamer &Out,
                               uint64_t &ErrorInfo,
                               bool MatchingInlineAsm) override;

  bool parseRegister(MCRegister &Reg, SMLoc &StartLoc, SMLoc &EndLoc) override;
  ParseStatus tryParseRegister(MCRegister &Reg, SMLoc &StartLoc,
                               SMLoc &EndLoc) override;

  bool parseInstruction(ParseInstructionInfo &Info, StringRef Name,
                        SMLoc NameLoc, OperandVector &Operands) override;
  bool isLabel(AsmToken &Token) override;
  bool parseLengthAnnotation(OperandVector &Operands);

  bool parseOperand(OperandVector &Operands);
  bool parseMemoryOperand(OperandVector &Operands);

  MCAsmParser &getParser() const { return Parser; }
  AsmLexer &getLexer() const { return Parser.getLexer(); }

public:
  BedrockAsmParser(const MCSubtargetInfo &STI, MCAsmParser &Parser,
                   const MCInstrInfo &MII, const MCTargetOptions &Options)
      : MCTargetAsmParser(Options, STI, MII), Parser(Parser) {
    MCAsmParserExtension::Initialize(Parser);
    setAvailableFeatures(ComputeAvailableFeatures(STI.getFeatureBits()));
  }
};

class BedrockOperand : public MCParsedAsmOperand {
public:
  enum MemBaseKind { MemReg, MemSP, MemPC, MemAbs, MemZero };
  enum MemUpdateKind { MemNoUpdate, MemPostInc, MemPreDec };
  enum ImmVariantKind {
    ImmNoVariant,
    ImmAbs64,
    ImmPCRel32
  };

private:
  enum KindTy { TokenKind, RegKind, ImmKind, MemKind } Kind;

  std::string Tok;
  MCRegister Register = Bedrock::NoRegister;
  const MCExpr *Imm = nullptr;
  ImmVariantKind ImmVariant = ImmNoVariant;
  MemBaseKind BaseKind = MemAbs;
  unsigned BaseReg = 0;
  const MCExpr *Disp = nullptr;
  bool HasDisp = false;
  MemUpdateKind BaseUpdate = MemNoUpdate;
  bool HasSegment = false;
  unsigned Segment = 0;
  bool HasIndex = false;
  unsigned IndexReg = 0;
  MemUpdateKind IndexUpdate = MemNoUpdate;
  SMLoc Start;
  SMLoc End;

public:
  BedrockOperand(StringRef Tok, SMLoc Start)
      : Kind(TokenKind), Tok(Tok), Start(Start), End(Start) {}

  BedrockOperand(MCRegister Register, SMLoc Start, SMLoc End)
      : Kind(RegKind), Register(Register), Start(Start), End(End) {}

  BedrockOperand(const MCExpr *Imm, SMLoc Start, SMLoc End,
                 ImmVariantKind ImmVariant = ImmNoVariant)
      : Kind(ImmKind), Imm(Imm), ImmVariant(ImmVariant), Start(Start),
        End(End) {}

  BedrockOperand(MemBaseKind BaseKind, unsigned BaseReg, const MCExpr *Disp,
                 bool HasDisp, SMLoc Start, SMLoc End,
                 MemUpdateKind BaseUpdate = MemNoUpdate,
                 bool HasSegment = false, unsigned Segment = 0,
                 bool HasIndex = false, unsigned IndexReg = 0,
                 MemUpdateKind IndexUpdate = MemNoUpdate)
      : Kind(MemKind), BaseKind(BaseKind), BaseReg(BaseReg), Disp(Disp),
        HasDisp(HasDisp), BaseUpdate(BaseUpdate), HasSegment(HasSegment),
        Segment(Segment), HasIndex(HasIndex), IndexReg(IndexReg),
        IndexUpdate(IndexUpdate), Start(Start),
        End(End) {}

  void addRegOperands(MCInst &Inst, unsigned N) const {
    assert(Kind == RegKind && "unexpected operand kind");
    assert(N == 1 && "invalid operand count");
    Inst.addOperand(MCOperand::createReg(Register));
  }

  void addImmOperands(MCInst &Inst, unsigned N) const {
    assert(Kind == ImmKind && "unexpected operand kind");
    assert(N == 1 && "invalid operand count");

    if (const auto *Value = dyn_cast<MCConstantExpr>(Imm)) {
      Inst.addOperand(MCOperand::createImm(Value->getValue()));
      return;
    }

    Inst.addOperand(MCOperand::createExpr(Imm));
  }

  bool isToken() const override { return Kind == TokenKind; }
  bool isReg() const override { return Kind == RegKind; }
  bool isImm() const override { return Kind == ImmKind; }
  bool isMem() const override { return Kind == MemKind; }

  template <unsigned Width> bool isSImm() const {
    if (!isImm())
      return false;
    int64_t Value;
    return Imm->evaluateAsAbsolute(Value) && isIntN(Width, Value);
  }

  template <unsigned Width> bool isUImm() const {
    if (!isImm())
      return false;
    int64_t Value;
    return Imm->evaluateAsAbsolute(Value) && isUIntN(Width, Value);
  }

  StringRef getToken() const {
    assert(Kind == TokenKind && "invalid access");
    return Tok;
  }

  MCRegister getReg() const override {
    assert(Kind == RegKind && "invalid access");
    return Register;
  }

  const MCExpr *getImm() const {
    assert(Kind == ImmKind && "invalid access");
    return Imm;
  }

  ImmVariantKind getImmVariant() const {
    assert(Kind == ImmKind && "invalid access");
    return ImmVariant;
  }

  MemBaseKind getMemBaseKind() const {
    assert(Kind == MemKind && "invalid access");
    return BaseKind;
  }

  unsigned getMemBaseReg() const {
    assert(Kind == MemKind && "invalid access");
    return BaseReg;
  }

  const MCExpr *getMemDisp() const {
    assert(Kind == MemKind && "invalid access");
    return Disp;
  }

  bool hasMemDisp() const {
    assert(Kind == MemKind && "invalid access");
    return HasDisp;
  }

  MemUpdateKind getMemBaseUpdate() const {
    assert(Kind == MemKind && "invalid access");
    return BaseUpdate;
  }

  bool hasMemSegment() const {
    assert(Kind == MemKind && "invalid access");
    return HasSegment;
  }

  unsigned getMemSegment() const {
    assert(Kind == MemKind && "invalid access");
    return Segment;
  }

  bool hasMemIndex() const {
    assert(Kind == MemKind && "invalid access");
    return HasIndex;
  }

  unsigned getMemIndexReg() const {
    assert(Kind == MemKind && "invalid access");
    return IndexReg;
  }

  MemUpdateKind getMemIndexUpdate() const {
    assert(Kind == MemKind && "invalid access");
    return IndexUpdate;
  }

  SMLoc getStartLoc() const override { return Start; }
  SMLoc getEndLoc() const override { return End; }

  void print(raw_ostream &OS, const MCAsmInfo &MAI) const override {
    switch (Kind) {
    case TokenKind:
      OS << "Token " << Tok;
      break;
    case RegKind:
      OS << "Register " << Register.id();
      break;
    case ImmKind:
      OS << "Immediate";
      break;
    case MemKind:
      OS << "Memory";
      break;
    }
  }

  static std::unique_ptr<BedrockOperand> createToken(StringRef Tok,
                                                     SMLoc Start) {
    return std::make_unique<BedrockOperand>(Tok, Start);
  }

  static std::unique_ptr<BedrockOperand> createReg(MCRegister Reg, SMLoc Start,
                                                   SMLoc End) {
    return std::make_unique<BedrockOperand>(Reg, Start, End);
  }

  static std::unique_ptr<BedrockOperand>
  createImm(const MCExpr *Imm, SMLoc Start, SMLoc End,
            ImmVariantKind ImmVariant = ImmNoVariant) {
    return std::make_unique<BedrockOperand>(Imm, Start, End, ImmVariant);
  }

  static std::unique_ptr<BedrockOperand>
  createMem(MemBaseKind BaseKind, unsigned BaseReg, const MCExpr *Disp,
            bool HasDisp, SMLoc Start, SMLoc End,
            MemUpdateKind BaseUpdate = MemNoUpdate, bool HasSegment = false,
            unsigned Segment = 0, bool HasIndex = false, unsigned IndexReg = 0,
            MemUpdateKind IndexUpdate = MemNoUpdate) {
    return std::make_unique<BedrockOperand>(
        BaseKind, BaseReg, Disp, HasDisp, Start, End, BaseUpdate, HasSegment,
        Segment, HasIndex, IndexReg, IndexUpdate);
  }
};

MCRegister getGPRByNo(unsigned RegNo) {
  static const MCRegister Regs[] = {
      Bedrock::R0,  Bedrock::R1,  Bedrock::R2,  Bedrock::R3,
      Bedrock::R4,  Bedrock::R5,  Bedrock::R6,  Bedrock::R7,
      Bedrock::R8,  Bedrock::R9,  Bedrock::R10, Bedrock::R11,
      Bedrock::R12, Bedrock::R13, Bedrock::R14, Bedrock::R15,
  };

  if (RegNo >= std::size(Regs))
    return Bedrock::NoRegister;
  return Regs[RegNo];
}

bool getRegNo(MCRegister Reg, unsigned &RegNo) {
  for (unsigned I = 0; I != 16; ++I) {
    if (Reg == getGPRByNo(I)) {
      RegNo = I;
      return true;
    }
  }
  return false;
}

bool parseRegisterAlias(StringRef Name, unsigned &RegNo) {
  if (Name.size() < 2)
    return false;

  char Prefix = Name.front();
  if (Prefix != 'd' && Prefix != 'a')
    return false;

  unsigned long long AliasNo;
  StringRef Tail = Name.drop_front();
  if (Tail.consumeInteger(10, AliasNo) || !Tail.empty() || AliasNo >= 8)
    return false;

  RegNo = Prefix == 'd' ? AliasNo : AliasNo + 8;
  return true;
}

bool parseNumberedRegister(StringRef Name, char Prefix, unsigned Limit,
                           unsigned &RegNo) {
  if (Name.size() < 2 || Name.front() != Prefix)
    return false;

  unsigned long long ParsedNo;
  StringRef Tail = Name.drop_front();
  if (Tail.consumeInteger(10, ParsedNo) || !Tail.empty() || ParsedNo >= Limit)
    return false;

  RegNo = ParsedNo;
  return true;
}

MCRegister matchBedrockRegisterName(StringRef Name) {
  unsigned RegNo;
  if (parseRegisterAlias(Name, RegNo))
    return getGPRByNo(RegNo);
  if (parseNumberedRegister(Name, 'r', 16, RegNo))
    return getGPRByNo(RegNo);
  return ::MatchRegisterName(Name);
}

bool getConstantImm(const BedrockOperand &Op, int64_t &Value) {
  return Op.isImm() && Op.getImm()->evaluateAsAbsolute(Value);
}

const MCExpr *getImmExpr(const BedrockOperand &Op) {
  return Op.isImm() ? Op.getImm() : nullptr;
}

bool isToken(const BedrockOperand &Op, StringRef Token) {
  return Op.isToken() && Op.getToken() == Token;
}

bool isStackPointer(const BedrockOperand &Op) {
  return isToken(Op, "sp") || (Op.isReg() && Op.getReg() == Bedrock::SP);
}

bool getAtomicOrderNo(StringRef Name, unsigned &OrderNo) {
  int Value = StringSwitch<int>(Name.lower())
                  .Case("relaxed", 0)
                  .Case("acquire", 1)
                  .Case("acq", 1)
                  .Case("release", 2)
                  .Case("rel", 2)
                  .Case("acqrel", 3)
                  .Case("acq_rel", 3)
                  .Case("seqcst", 4)
                  .Case("seq_cst", 4)
                  .Default(-1);
  if (Value < 0)
    return false;
  OrderNo = Value;
  return true;
}

bool isAtomicOrderMnemonic(StringRef Mnemonic) {
  StringRef Base = Mnemonic.split('.').first;
  return StringSwitch<bool>(Base)
      .Cases({"cmpxchg", "fetchadd", "fetchand", "fetchor"}, true)
      .Cases({"fetchsub", "fetchxor"}, true)
      .Default(false);
}

bool getSRegNo(StringRef Name, unsigned &RegNo) {
  int Value = StringSwitch<int>(Name)
                  .Case("ds", BedrockMC::SegmentDS)
                  .Case("ss", BedrockMC::SegmentSS)
                  .Case("xs", BedrockMC::SegmentXS)
                  .Case("gs0", BedrockMC::SegmentGS0)
                  .Case("gs1", BedrockMC::SegmentGS1)
                  .Case("gs2", BedrockMC::SegmentGS2)
                  .Case("gs3", BedrockMC::SegmentGS3)
                  .Case("gs4", BedrockMC::SegmentGS4)
                  .Default(-1);
  if (Value < 0)
    return false;
  RegNo = Value;
  return true;
}

bool getSRegNo(const BedrockOperand &Op, unsigned &RegNo) {
  if (Op.isToken())
    return getSRegNo(Op.getToken(), RegNo);
  if (!Op.isReg())
    return false;
  switch (Op.getReg()) {
  case Bedrock::DS:
    RegNo = BedrockMC::SegmentDS;
    return true;
  case Bedrock::SS:
    RegNo = BedrockMC::SegmentSS;
    return true;
  case Bedrock::XS:
    RegNo = BedrockMC::SegmentXS;
    return true;
  case Bedrock::GS0:
    RegNo = BedrockMC::SegmentGS0;
    return true;
  case Bedrock::GS1:
    RegNo = BedrockMC::SegmentGS1;
    return true;
  case Bedrock::GS2:
    RegNo = BedrockMC::SegmentGS2;
    return true;
  case Bedrock::GS3:
    RegNo = BedrockMC::SegmentGS3;
    return true;
  case Bedrock::GS4:
    RegNo = BedrockMC::SegmentGS4;
    return true;
  default:
    return false;
  }
}

bool isCS(const BedrockOperand &Op) {
  return (Op.isToken() && Op.getToken() == "cs") ||
         (Op.isReg() && Op.getReg() == Bedrock::CS);
}

struct RawFixup {
  unsigned Offset;
  MCFixupKind Kind;
  const MCExpr *Expr;
};

void appendLE(SmallVectorImpl<uint8_t> &Bytes, uint64_t Value, unsigned Width) {
  for (unsigned I = 0; I != Width; ++I)
    Bytes.push_back((Value >> (I * 8)) & 0xff);
}

bool appendExprTail(const MCExpr *Expr, unsigned Width,
                    SmallVectorImpl<uint8_t> &Tail,
                    SmallVectorImpl<RawFixup> *Fixups, MCFixupKind Kind) {
  if (!Fixups)
    return false;

  unsigned Offset = Tail.size();
  appendLE(Tail, 0, Width);
  Fixups->push_back({Offset, Kind, Expr});
  return true;
}

bool parseConditionSuffix(StringRef Suffix, unsigned &Cond, bool AllowTF) {
  int Value = StringSwitch<int>(Suffix)
                  .Case("t", AllowTF ? 0x0 : -1)
                  .Case("f", AllowTF ? 0x1 : -1)
                  .Case("eq", 0x2)
                  .Case("z", 0x2)
                  .Case("ne", 0x3)
                  .Case("nz", 0x3)
                  .Case("ult", 0x4)
                  .Case("c", 0x4)
                  .Case("uge", 0x5)
                  .Case("nc", 0x5)
                  .Case("mi", 0x6)
                  .Case("n", 0x6)
                  .Case("pl", 0x7)
                  .Case("nn", 0x7)
                  .Case("vs", 0x8)
                  .Case("v", 0x8)
                  .Case("vc", 0x9)
                  .Case("nv", 0x9)
                  .Case("ule", 0xa)
                  .Case("ugt", 0xb)
                  .Case("lt", 0xc)
                  .Case("ge", 0xd)
                  .Case("le", 0xe)
                  .Case("gt", 0xf)
                  .Default(-1);
  if (Value < 0)
    return false;

  Cond = Value;
  return true;
}

bool getConditionSuffix(StringRef Mnemonic, StringRef Base, unsigned &Cond,
                        bool AllowTF) {
  if (!Mnemonic.consume_front(Base))
    return false;
  return parseConditionSuffix(Mnemonic, Cond, AllowTF);
}

bool getConditionSuffix(StringRef Mnemonic, StringRef Base, unsigned &Cond) {
  return getConditionSuffix(Mnemonic, Base, Cond, /*AllowTF=*/false);
}

bool getConditionSizeSuffix(StringRef Mnemonic, StringRef Base, unsigned &Cond,
                            unsigned &Size, bool AllowTF) {
  if (!Mnemonic.consume_front(Base))
    return false;

  std::pair<StringRef, StringRef> Parts = Mnemonic.rsplit('.');
  if (Parts.second.empty() || Parts.first.empty())
    return false;

  if (!parseConditionSuffix(Parts.first, Cond, AllowTF))
    return false;

  Size = StringSwitch<unsigned>(Parts.second)
             .Case("b", 0)
             .Case("w", 1)
             .Case("l", 2)
             .Case("q", 3)
             .Default(4);
  return Size < 4;
}

StringRef getCanonicalConditionSuffix(unsigned Cond) {
  switch (Cond) {
  case 0x0:
    return "t";
  case 0x1:
    return "f";
  case 0x2:
    return "eq";
  case 0x3:
    return "ne";
  case 0x4:
    return "ult";
  case 0x5:
    return "uge";
  case 0x6:
    return "mi";
  case 0x7:
    return "pl";
  case 0x8:
    return "vs";
  case 0x9:
    return "vc";
  case 0xa:
    return "ule";
  case 0xb:
    return "ugt";
  case 0xc:
    return "lt";
  case 0xd:
    return "ge";
  case 0xe:
    return "le";
  case 0xf:
    return "gt";
  default:
    llvm_unreachable("invalid Bedrock condition code");
  }
}

void canonicalizeConditionMnemonic(std::string &Mnemonic) {
  static constexpr const char *SizedBases[] = {"cmpj", "testj"};
  StringRef Name(Mnemonic);
  for (const char *Base : SizedBases) {
    unsigned Cond;
    unsigned Size;
    if (!getConditionSizeSuffix(Name, Base, Cond, Size, /*AllowTF=*/false))
      continue;

    StringRef BaseRef(Base);
    StringRef Suffix = getCanonicalConditionSuffix(Cond);
    Mnemonic.assign(BaseRef.data(), BaseRef.size());
    Mnemonic.append(Suffix.data(), Suffix.size());
    Mnemonic.push_back('.');
    Mnemonic.push_back("bwlq"[Size]);
    return;
  }

  unsigned DJCond;
  if (getConditionSuffix(Name, "dj", DJCond, /*AllowTF=*/true)) {
    StringRef Suffix = getCanonicalConditionSuffix(DJCond);
    Mnemonic.assign("dj");
    Mnemonic.append(Suffix.data(), Suffix.size());
    return;
  }

  static constexpr const char *Bases[] = {"call", "set", "j"};
  for (const char *Base : Bases) {
    unsigned Cond;
    if (!getConditionSuffix(Name, Base, Cond))
      continue;

    StringRef BaseRef(Base);
    StringRef Suffix = getCanonicalConditionSuffix(Cond);
    Mnemonic.assign(BaseRef.data(), BaseRef.size());
    Mnemonic.append(Suffix.data(), Suffix.size());
    return;
  }
}

bool appendSignedAuto(int64_t Value, SmallVectorImpl<uint8_t> &Tail,
                      unsigned &WidthCode) {
  if (isIntN(8, Value)) {
    WidthCode = 0;
    appendLE(Tail, static_cast<uint64_t>(Value), 1);
    return true;
  }
  if (isIntN(16, Value)) {
    WidthCode = 1;
    appendLE(Tail, static_cast<uint64_t>(Value), 2);
    return true;
  }
  if (isIntN(32, Value)) {
    WidthCode = 2;
    appendLE(Tail, static_cast<uint64_t>(Value), 4);
    return true;
  }

  WidthCode = 3;
  appendLE(Tail, static_cast<uint64_t>(Value), 8);
  return true;
}

bool appendSignedAuto(const MCExpr *Expr, SmallVectorImpl<uint8_t> &Tail,
                      unsigned &WidthCode, SmallVectorImpl<RawFixup> *Fixups,
                      MCFixupKind Kind = FK_Data_4) {
  int64_t Value;
  if (Expr->evaluateAsAbsolute(Value))
    return appendSignedAuto(Value, Tail, WidthCode);

  WidthCode = 2;
  return appendExprTail(Expr, 4, Tail, Fixups, Kind);
}

/// Write a signed immediate and give the code of its width.
bool encodeAutoImmediate(const BedrockOperand &Op, unsigned &WidthCode,
                         SmallVectorImpl<uint8_t> &Tail,
                         SmallVectorImpl<RawFixup> *Fixups) {
  if (!Op.isImm())
    return false;
  if (Op.getImmVariant() == BedrockOperand::ImmAbs64) {
    WidthCode = 3;
    int64_t Value;
    if (Op.getImm()->evaluateAsAbsolute(Value)) {
      appendLE(Tail, static_cast<uint64_t>(Value), 8);
      return true;
    }
    return appendExprTail(Op.getImm(), 8, Tail, Fixups, FK_Data_8);
  }
  MCFixupKind Kind = Op.getImmVariant() == BedrockOperand::ImmPCRel32
                         ? MCFixupKind(Bedrock::fixup_bedrock_pcrel32)
                         : MCFixupKind(Bedrock::fixup_bedrock_imm32);
  return appendSignedAuto(Op.getImm(), Tail, WidthCode, Fixups, Kind);
}

/// Write the descriptor and the displacement of an address to Tail and give the
/// value of its EA field.
bool encodeCompactEA(const BedrockOperand &Op, uint8_t &EA,
                     SmallVectorImpl<uint8_t> &Tail,
                     SmallVectorImpl<RawFixup> *Fixups = nullptr) {
  using BedrockMC::EABase;
  using BedrockMC::EAUpdate;
  if (!Op.isMem())
    return false;

  EABase Base;
  switch (Op.getMemBaseKind()) {
  case BedrockOperand::MemReg:
    Base = EABase::GPR;
    break;
  case BedrockOperand::MemSP:
    Base = EABase::SP;
    break;
  case BedrockOperand::MemPC:
    Base = EABase::PC;
    break;
  case BedrockOperand::MemZero:
    Base = EABase::Zero;
    break;
  case BedrockOperand::MemAbs:
    Base = EABase::Abs;
    break;
  }
  // The base of an indexed address has no update.
  if (Op.hasMemIndex() && Op.getMemBaseUpdate() != BedrockOperand::MemNoUpdate)
    return false;
  EAUpdate Update = EAUpdate::None;
  switch (Op.hasMemIndex() ? Op.getMemIndexUpdate() : Op.getMemBaseUpdate()) {
  case BedrockOperand::MemNoUpdate:
    break;
  case BedrockOperand::MemPostInc:
    Update = EAUpdate::PostInc;
    break;
  case BedrockOperand::MemPreDec:
    Update = EAUpdate::PreDec;
    break;
  }

  auto FindShape = [&](bool HasSegment) {
    return llvm::find_if(BedrockMC::getEAShapes(), [&](const auto &S) {
      return S.Base == Base && S.HasSegment == HasSegment &&
             S.HasIndex == Op.hasMemIndex() && S.HasDisp == Op.hasMemDisp() &&
             S.Update == Update;
    });
  };
  // An address on a GPR is in the default segment unless it names another one.
  // Some of these addresses only have a form that names the segment.
  unsigned Segment =
      Op.hasMemSegment() ? Op.getMemSegment() : BedrockMC::DefaultSegment;
  const BedrockMC::EAShape *Shape = FindShape(Op.hasMemSegment());
  if (Shape == BedrockMC::getEAShapes().end() && !Op.hasMemSegment() &&
      Base == EABase::GPR)
    Shape = FindShape(/*HasSegment=*/true);
  if (Shape == BedrockMC::getEAShapes().end())
    return false;

  SmallVector<uint8_t, 8> Disp;
  SmallVector<RawFixup, 1> DispFixups;
  unsigned WidthCode = 0;
  if (Base == EABase::Abs) {
    int64_t Value;
    if (!Op.getMemDisp()->evaluateAsAbsolute(Value)) {
      if (!appendExprTail(Op.getMemDisp(), 4, Disp, &DispFixups, FK_Data_4))
        return false;
    } else {
      WidthCode = !isIntN(32, Value);
      appendLE(Disp, static_cast<uint64_t>(Value), WidthCode ? 8 : 4);
    }
  } else if (Shape->HasDisp) {
    MCFixupKind Kind = Base == EABase::PC
                           ? MCFixupKind(Bedrock::fixup_bedrock_pcrel32)
                           : MCFixupKind(Bedrock::fixup_bedrock_disp32);
    if (!appendSignedAuto(Op.getMemDisp(), Disp, WidthCode, &DispFixups, Kind))
      return false;
  }

  SmallVector<BedrockISA::FieldValue, 5> Fields = {{'d', WidthCode}};
  if (Base == EABase::GPR)
    Fields.append({{'r', Op.getMemBaseReg()}, {'b', Op.getMemBaseReg()}});
  if (Shape->HasSegment)
    Fields.push_back({'s', Segment});
  if (Op.hasMemIndex())
    Fields.push_back({'i', Op.getMemIndexReg()});
  EA = BedrockISA::encodeEA(Shape->Form, Fields, Tail);
  if (!DispFixups.empty() && !Fixups)
    return false;
  for (RawFixup &Fixup : DispFixups) {
    Fixup.Offset += Tail.size();
    Fixups->push_back(Fixup);
  }
  Tail.append(Disp.begin(), Disp.end());
  return true;
}

using PatternFieldValue = BedrockISA::FieldValue;

/// Write an opcode and what follows it, and move the fixups past the opcode.
bool encodeWithTail(StringRef Pattern, ArrayRef<PatternFieldValue> Fields,
                    ArrayRef<uint8_t> Tail, SmallVectorImpl<uint8_t> &Bytes,
                    SmallVectorImpl<RawFixup> &Fixups) {
  if (!BedrockISA::encodeOpcode(
          Pattern, BedrockISA::applyFields(Pattern, Fields), Tail, Bytes))
    return false;
  for (RawFixup &Fixup : Fixups)
    Fixup.Offset += BedrockISA::getOpcodeBytes(Pattern);
  return true;
}

void createRawExprInst(ArrayRef<uint8_t> Bytes, ArrayRef<RawFixup> Fixups,
                       MCInst &Inst) {
  Inst.setOpcode(Bedrock::RAW_EXPR);
  Inst.addOperand(MCOperand::createImm(Fixups.size()));
  for (const RawFixup &Fixup : Fixups) {
    Inst.addOperand(MCOperand::createImm(Fixup.Offset));
    Inst.addOperand(MCOperand::createImm(Fixup.Kind));
    Inst.addOperand(MCOperand::createExpr(Fixup.Expr));
  }
  for (uint8_t Byte : Bytes)
    Inst.addOperand(MCOperand::createImm(Byte));
}

void createRawInst(ArrayRef<uint8_t> Bytes, ArrayRef<RawFixup> Fixups,
                   MCInst &Inst) {
  if (Fixups.empty()) {
    BedrockMC::createRawInst(Bytes, Inst);
    return;
  }

  createRawExprInst(Bytes, Fixups, Inst);
}

bool matchScalarMnemonic(const BedrockMC::ScalarEncodingForm &Form,
                         StringRef Mnemonic, unsigned &Suffix,
                         unsigned &Condition) {
  Suffix = 0;
  Condition = 0;
  StringRef Stem = Mnemonic;
  if (Form.SuffixField != '\0') {
    auto Parts = Mnemonic.rsplit('.');
    if (Parts.first.empty() || Parts.second.size() != 1)
      return false;
    Stem = Parts.first;
    size_t Index = StringRef(Form.Suffixes).find(Parts.second.front());
    if (Index == StringRef::npos || Index >= 16 ||
        (Form.AllowedSuffixMask & (1u << Index)) == 0)
      return false;
    Suffix = Index;
  }

  if (Form.ConditionField == '\0')
    return Stem == Form.Mnemonic;
  if (!Stem.consume_front(Form.Mnemonic) || Stem.empty())
    return false;
  return parseConditionSuffix(Stem, Condition, /*AllowTF=*/true) &&
         (Form.AllowedConditionMask & (1u << Condition)) != 0;
}

bool tryEncodeScalarTableInstruction(OperandVector &Operands,
                                     SmallVectorImpl<uint8_t> &Bytes,
                                     SmallVectorImpl<RawFixup> &Fixups,
                                     unsigned RequestedLength = 0) {
  if (Operands.empty() || !Operands[0]->isToken())
    return false;
  StringRef Mnemonic =
      static_cast<const BedrockOperand &>(*Operands[0]).getToken();
  auto GetOp = [&](unsigned I) -> const BedrockOperand & {
    return static_cast<const BedrockOperand &>(*Operands[I]);
  };
  SmallVector<uint8_t, 16> BestBytes;
  SmallVector<RawFixup, 4> BestFixups;

  for (const BedrockMC::ScalarEncodingForm &Form :
       BedrockMC::scalarEncodingForms()) {
    if (Operands.size() != Form.OperandCount + 1)
      continue;
    unsigned Suffix = 0;
    unsigned Condition = 0;
    if (!matchScalarMnemonic(Form, Mnemonic, Suffix, Condition))
      continue;

    SmallVector<PatternFieldValue, 8> Fields;
    if (Form.ConstantField != '\0')
      Fields.push_back({static_cast<char>(Form.ConstantField),
                        Form.ConstantValue});
    SmallVector<uint8_t, 8> DescriptorTail;
    SmallVector<uint8_t, 8> PayloadTail;
    unsigned StandalonePayloadBytes = 0;
    SmallVector<RawFixup, 4> CandidateFixups;
    if (Form.SuffixField != '\0')
      Fields.push_back({static_cast<char>(Form.SuffixField), Suffix});
    if (Form.ConditionField != '\0')
      Fields.push_back({static_cast<char>(Form.ConditionField), Condition});
    unsigned ExplicitValues[4] = {};
    bool Valid = true;
    for (unsigned I : Form.payloadOrder()) {
      BedrockMC::ScalarOperandDesc Desc = Form.operand(I);
      const BedrockOperand &Op = GetOp(I + 1);
      unsigned Value = 0;
      switch (Desc.Kind) {
      case BedrockMC::ScalarOperandKind::GPR:
        Valid = Op.isReg() && getRegNo(Op.getReg(), Value);
        break;
      case BedrockMC::ScalarOperandKind::Segment:
        Valid = getSRegNo(Op, Value);
        break;
      case BedrockMC::ScalarOperandKind::EA: {
        uint8_t EA = 0;
        SmallVector<uint8_t, 10> EncodedEA;
        SmallVector<RawFixup, 2> EAFixups;
        Valid = encodeCompactEA(Op, EA, EncodedEA, &EAFixups);
        unsigned DescriptorBytes = 0;
        unsigned PayloadBytes = 0;
        Valid =
            Valid &&
            BedrockISA::getEALayout(EA, DescriptorBytes, PayloadBytes) &&
            EncodedEA.size() == DescriptorBytes + PayloadBytes;
        if (Valid) {
          DescriptorTail.append(EncodedEA.begin(),
                                EncodedEA.begin() + DescriptorBytes);
          unsigned PayloadBase = PayloadTail.size();
          PayloadTail.append(EncodedEA.begin() + DescriptorBytes,
                             EncodedEA.end());
          for (RawFixup Fixup : EAFixups) {
            if (Fixup.Offset < DescriptorBytes) {
              Valid = false;
              break;
            }
            Fixup.Offset = PayloadBase + Fixup.Offset - DescriptorBytes;
            CandidateFixups.push_back(Fixup);
          }
        }
        Value = EA;
        break;
      }
      case BedrockMC::ScalarOperandKind::AutoImmediate:
        Valid = encodeAutoImmediate(Op, Value, PayloadTail, &CandidateFixups);
        break;
      case BedrockMC::ScalarOperandKind::Immediate: {
        int64_t Imm = 0;
        Valid = getConstantImm(Op, Imm) &&
                (Desc.Signed ? isIntN(Desc.Width, Imm)
                             : (Imm >= 0 && isUIntN(Desc.Width, Imm)));
        if (Valid)
          Value = static_cast<unsigned>(Imm) & ((1u << Desc.Width) - 1);
        break;
      }
      case BedrockMC::ScalarOperandKind::MemoryOrder: {
        int64_t Order = 0;
        Valid = getConstantImm(Op, Order) && Order >= 0 &&
                isUIntN(Desc.Width, Order);
        if (Valid)
          Value = static_cast<unsigned>(Order);
        break;
      }
      case BedrockMC::ScalarOperandKind::TailSigned: {
        int64_t Imm = 0;
        Valid = getConstantImm(Op, Imm) && isIntN(Desc.Width, Imm);
        if (Valid) {
          Value = static_cast<unsigned>(Imm);
          appendLE(PayloadTail, static_cast<uint64_t>(Imm), Desc.Width / 8);
          StandalonePayloadBytes += Desc.Width / 8;
        }
        break;
      }
      case BedrockMC::ScalarOperandKind::RegisterSelector: {
        int64_t Imm = 0;
        uint64_t Selector = 0;
        Valid =
            (getConstantImm(Op, Imm) && Imm >= 0 && isUIntN(Desc.Width, Imm));
        if (!Valid && Op.isToken())
          Valid = BedrockMC::lookupRegisterSelector(Desc.FixedValue,
                                                    Op.getToken(), Selector);
        else if (Valid)
          Selector = static_cast<uint64_t>(Imm);
        if (Valid) {
          Value = static_cast<unsigned>(Selector);
          if (Desc.Field == '\0') {
            appendLE(PayloadTail, Selector, Desc.Width / 8);
            StandalonePayloadBytes += Desc.Width / 8;
          }
        }
        break;
      }
      case BedrockMC::ScalarOperandKind::FixedSP:
        Valid = isStackPointer(Op);
        break;
      case BedrockMC::ScalarOperandKind::FixedCS:
        Valid = isCS(Op);
        break;
      case BedrockMC::ScalarOperandKind::FixedImmediate: {
        int64_t Imm = 0;
        Valid = getConstantImm(Op, Imm) &&
                static_cast<uint64_t>(Imm) == Desc.FixedValue;
        break;
      }
      default:
        Valid = false;
        break;
      }
      if (!Valid)
        break;
      if (Desc.Field != '\0') {
        if (Desc.Kind != BedrockMC::ScalarOperandKind::RegisterSelector &&
            !Desc.allows(Value)) {
          Valid = false;
          break;
        }
        Fields.push_back({Desc.Field, Value});
      }
      ExplicitValues[I] = Value;
    }
    if (!Valid)
      continue;
    if (Form.distinctOperandA() >= 0 && Form.distinctOperandB() >= 0 &&
        ExplicitValues[Form.distinctOperandA()] ==
            ExplicitValues[Form.distinctOperandB()])
      continue;

    StringRef Pattern(Form.Pattern);
    if (StandalonePayloadBytes != Form.FixedPayloadBytes)
      continue;
    for (RawFixup &Fixup : CandidateFixups)
      Fixup.Offset += DescriptorTail.size();
    SmallVector<uint8_t, 16> Tail(DescriptorTail.begin(), DescriptorTail.end());
    Tail.append(PayloadTail.begin(), PayloadTail.end());
    SmallVector<uint8_t, 16> CandidateBytes;
    bool Encoded =
        encodeWithTail(Pattern, Fields, Tail, CandidateBytes, CandidateFixups);
    bool CandidateIsExact =
        RequestedLength != 0 && CandidateBytes.size() == RequestedLength;
    bool BestIsExact =
        RequestedLength != 0 && BestBytes.size() == RequestedLength;
    if (Encoded && (BestBytes.empty() || (CandidateIsExact && !BestIsExact) ||
                    (CandidateIsExact == BestIsExact &&
                     CandidateBytes.size() < BestBytes.size()))) {
      BestBytes = std::move(CandidateBytes);
      BestFixups = std::move(CandidateFixups);
    }
  }
  if (BestBytes.empty())
    return false;
  Bytes.append(BestBytes.begin(), BestBytes.end());
  Fixups.append(BestFixups.begin(), BestFixups.end());
  return true;
}

bool extractLengthOperands(OperandVector &Operands, unsigned &RequestedLength,
                           bool &HasExplicitPadding,
                           SmallVectorImpl<uint8_t> &PaddingBytes,
                           OperandVector &BodyOperands) {
  if (Operands.size() < 4)
    return false;

  const auto &MarkerOp = static_cast<const BedrockOperand &>(*Operands[0]);
  if (!MarkerOp.isToken() || MarkerOp.getToken() != "__len")
    return false;

  int64_t LengthValue = 0;
  int64_t PaddingCount = 0;
  if (!getConstantImm(static_cast<const BedrockOperand &>(*Operands[1]),
                      LengthValue) ||
      !getConstantImm(static_cast<const BedrockOperand &>(*Operands[2]),
                      PaddingCount) ||
      LengthValue < 3 || LengthValue > BedrockISA::MaxInstructionBytes || PaddingCount < -1 ||
      static_cast<uint64_t>(PaddingCount + 3) > Operands.size())
    return false;

  RequestedLength = LengthValue;
  HasExplicitPadding = PaddingCount >= 0;
  for (int64_t I = 0; I < PaddingCount; ++I) {
    int64_t Byte = 0;
    if (!getConstantImm(static_cast<const BedrockOperand &>(*Operands[3 + I]),
                        Byte) ||
        !isUInt<8>(Byte))
      return false;
    PaddingBytes.push_back(static_cast<uint8_t>(Byte));
  }
  unsigned BodyStart = 3 + (HasExplicitPadding ? PaddingCount : 0);
  for (unsigned I = BodyStart; I != Operands.size(); ++I)
    BodyOperands.push_back(std::move(Operands[I]));
  return true;
}

bool tryEncodeSymbolicInstruction(OperandVector &Operands,
                                  SmallVectorImpl<uint8_t> &Bytes,
                                  SmallVectorImpl<RawFixup> &Fixups);

bool applyRequestedLength(unsigned RequestedLength, bool HasExplicitPadding,
                          ArrayRef<uint8_t> PaddingBytes,
                          SmallVectorImpl<uint8_t> &Bytes,
                          SmallVectorImpl<RawFixup> &Fixups) {
  uint64_t RequiredLength = 0;
  if (!BedrockMC::getInstructionSize(Bytes, RequiredLength) || Bytes.empty() ||
      (Bytes[0] & 0xc0) != 0xc0 || RequestedLength < RequiredLength)
    return false;

  unsigned PaddingLength = RequestedLength - RequiredLength;
  if (HasExplicitPadding && PaddingBytes.size() != PaddingLength)
    return false;
  if (PaddingLength != 0) {
    for (RawFixup &Fixup : Fixups) {
      if (Fixup.Offset >= RequiredLength)
        Fixup.Offset += PaddingLength;
    }
    if (HasExplicitPadding)
      Bytes.insert(Bytes.begin() + RequiredLength, PaddingBytes.begin(),
                   PaddingBytes.end());
    else
      Bytes.insert(Bytes.begin() + RequiredLength, PaddingLength, 0);
  }
  Bytes[0] = (Bytes[0] & 0xc3) | ((RequestedLength - 3) << 2);
  return true;
}

bool tryEncodeSymbolicInstruction(OperandVector &Operands,
                                  SmallVectorImpl<uint8_t> &Bytes,
                                  SmallVectorImpl<RawFixup> &Fixups) {
  if (Operands.empty() || !Operands[0]->isToken())
    return false;

  StringRef Mnemonic = static_cast<BedrockOperand &>(*Operands[0]).getToken();
  auto GetOp = [&](unsigned I) -> const BedrockOperand & {
    return static_cast<const BedrockOperand &>(*Operands[I]);
  };

  if (Operands.size() == 2 && GetOp(1).isImm()) {
    int64_t Absolute;
    if (getConstantImm(GetOp(1), Absolute))
      return false;
    if (GetOp(1).getImmVariant() == BedrockOperand::ImmAbs64)
      return false;

    using BedrockISA::Form;
    unsigned Cond = 0;
    Form Transfer;
    bool IsCall = false;
    if (Mnemonic == "jmp") {
      Transfer = Form::JMP_rel;
    } else if (getConditionSuffix(Mnemonic, "j", Cond)) {
      Transfer = Form::Jcc_rel;
    } else if (Mnemonic == "call") {
      Transfer = Form::CALL_rel;
      IsCall = true;
    } else if (getConditionSuffix(Mnemonic, "call", Cond)) {
      Transfer = Form::CALLcc_rel;
      IsCall = true;
    } else {
      return false;
    }

    // Start with a 16-bit displacement. The backend can relax it.
    Bytes.append(
        BedrockISA::encodeForm(Transfer, {{'c', Cond}, {'z', 0}}, {0, 0}));
    MCFixupKind Kind = IsCall ? MCFixupKind(Bedrock::fixup_bedrock_call16)
                              : MCFixupKind(Bedrock::fixup_bedrock_brdisp16);
    Fixups.push_back(
        {BedrockISA::getOpcodeBytes(Transfer), Kind, getImmExpr(GetOp(1))});
    return true;
  }

  return false;
}

} // end anonymous namespace

bool BedrockAsmParser::matchAndEmitInstruction(SMLoc IDLoc, unsigned &Opcode,
                                               OperandVector &Operands,
                                               MCStreamer &Out,
                                               uint64_t &ErrorInfo,
                                               bool MatchingInlineAsm) {
  MCInst Inst;
  unsigned RequestedLength = 0;
  bool HasExplicitPadding = false;
  SmallVector<uint8_t, 16> PaddingBytes;
  SmallVector<std::unique_ptr<MCParsedAsmOperand>, 8> LengthBodyOperands;
  bool HasRequestedLength = extractLengthOperands(
      Operands, RequestedLength, HasExplicitPadding, PaddingBytes,
      LengthBodyOperands);
  OperandVector &EffectiveOperands =
      HasRequestedLength ? LengthBodyOperands : Operands;
  unsigned EncodingLengthHint =
      HasRequestedLength && HasExplicitPadding &&
              PaddingBytes.size() <= RequestedLength
          ? RequestedLength - PaddingBytes.size()
          : RequestedLength;

  auto EmitRawInstruction = [&](SmallVectorImpl<uint8_t> &RawBytes,
                                SmallVectorImpl<RawFixup> &RawFixups) {
    if (HasRequestedLength &&
        !applyRequestedLength(RequestedLength, HasExplicitPadding,
                              PaddingBytes, RawBytes, RawFixups)) {
      if (HasExplicitPadding)
        return Error(IDLoc, "explicit LEN padding byte count must equal "
                            "requested length minus required instruction "
                            "length");
      return Error(IDLoc, "LEN requires an extended instruction and must cover "
                          "its required length");
    }
    createRawInst(RawBytes, RawFixups, Inst);
    Inst.setLoc(IDLoc);
    Out.emitInstruction(Inst, *STI);
    return false;
  };

  SmallVector<uint8_t, 16> RawBytes;
  SmallVector<RawFixup, 4> RawFixups;
  if (tryEncodeScalarTableInstruction(EffectiveOperands, RawBytes, RawFixups,
                                      EncodingLengthHint))
    return EmitRawInstruction(RawBytes, RawFixups);

  if (tryEncodeSymbolicInstruction(EffectiveOperands, RawBytes, RawFixups))
    return EmitRawInstruction(RawBytes, RawFixups);

  if (HasRequestedLength)
    return Error(IDLoc, "invalid instruction after LEN");

  unsigned MatchResult = MatchInstructionImpl(EffectiveOperands, Inst,
                                              ErrorInfo, MatchingInlineAsm);

  if (MatchResult == Match_Success) {
    Inst.setLoc(IDLoc);
    Out.emitInstruction(Inst, *STI);
    return false;
  }

  switch (MatchResult) {
  case Match_MnemonicFail:
    return Error(IDLoc, "invalid instruction mnemonic");
  case Match_InvalidOperand: {
    SMLoc ErrorLoc = IDLoc;
    if (ErrorInfo != ~0U && ErrorInfo < Operands.size())
      ErrorLoc =
          static_cast<BedrockOperand &>(*Operands[ErrorInfo]).getStartLoc();
    return Error(ErrorLoc, "invalid operand for instruction");
  }
  default:
    return true;
  }
}

static MCRegister MatchRegisterName(StringRef Name);

bool BedrockAsmParser::parseRegister(MCRegister &Reg, SMLoc &StartLoc,
                                     SMLoc &EndLoc) {
  ParseStatus Res = tryParseRegister(Reg, StartLoc, EndLoc);
  if (Res.isSuccess())
    return false;
  return Error(StartLoc, "invalid register name");
}

ParseStatus BedrockAsmParser::tryParseRegister(MCRegister &Reg, SMLoc &StartLoc,
                                               SMLoc &EndLoc) {
  if (getLexer().getKind() != AsmToken::Identifier)
    return ParseStatus::NoMatch;

  StringRef Name = getLexer().getTok().getIdentifier();
  Reg = matchBedrockRegisterName(Name.lower());
  if (Reg == Bedrock::NoRegister)
    return ParseStatus::NoMatch;

  StartLoc = getLexer().getTok().getLoc();
  EndLoc = getLexer().getTok().getEndLoc();
  getLexer().Lex();
  return ParseStatus::Success;
}

bool BedrockAsmParser::parseOperand(OperandVector &Operands) {
  if (getLexer().is(AsmToken::Error))
    return Error(getLexer().getErrLoc(), getLexer().getErr());
  if (getLexer().is(AsmToken::LBrac))
    return parseMemoryOperand(Operands);

  MCRegister Reg;
  SMLoc StartLoc;
  SMLoc EndLoc;
  ParseStatus RegStatus = tryParseRegister(Reg, StartLoc, EndLoc);
  if (RegStatus.isSuccess()) {
    Operands.push_back(BedrockOperand::createReg(Reg, StartLoc, EndLoc));
    return false;
  }

  if (getLexer().is(AsmToken::Identifier)) {
    StringRef Name = getLexer().getTok().getIdentifier();
    std::string Lower = Name.lower();
    if (Lower == "sp" || Lower == "pc" || Lower == "cs" || Lower == "ds" ||
        Lower == "ss" || Lower == "xs" || Lower == "gs0" || Lower == "gs1" || Lower == "gs2" ||
        Lower == "gs3" || Lower == "gs4" || Lower == "gs5" ||
        BedrockMC::isRegisterSelectorName(Lower)) {
      StartLoc = getLexer().getTok().getLoc();
      Operands.push_back(BedrockOperand::createToken(Lower, StartLoc));
      getLexer().Lex();
      return false;
    }
  }

  if (getLexer().is(AsmToken::Identifier)) {
    StringRef Name = getLexer().getTok().getIdentifier();
    size_t At = Name.find('@');
    if (At != StringRef::npos) {
      StartLoc = getLexer().getTok().getLoc();
      StringRef SymbolName = Name.take_front(At);
      StringRef VariantName = Name.drop_front(At + 1);
      auto Variant =
          StringSwitch<BedrockOperand::ImmVariantKind>(VariantName.lower())
              .Case("abs64", BedrockOperand::ImmAbs64)
              .Case("pcrel32", BedrockOperand::ImmPCRel32)
              .Default(BedrockOperand::ImmNoVariant);
      if (SymbolName.empty() || Variant == BedrockOperand::ImmNoVariant)
        return Error(getLexer().getTok().getLoc(),
                     "invalid Bedrock symbol variant");

      EndLoc = getLexer().getTok().getEndLoc();
      getLexer().Lex();

      const MCExpr *Expr = MCSymbolRefExpr::create(
          getParser().getContext().getOrCreateSymbol(SymbolName),
          getParser().getContext());
      Operands.push_back(
          BedrockOperand::createImm(Expr, StartLoc, EndLoc, Variant));
      return false;
    }
  }

  if ((getLexer().is(AsmToken::Identifier) ||
       getLexer().is(AsmToken::String)) &&
      getLexer().peekTok().is(AsmToken::At)) {
    StartLoc = getLexer().getTok().getLoc();
    std::string SymbolName = getLexer().getTok().getIdentifier().str();
    bool IsQuoted = getLexer().is(AsmToken::String);
    getLexer().Lex();
    getLexer().Lex();

    if (!getLexer().is(AsmToken::Identifier))
      return Error(getLexer().getLoc(), "expected Bedrock symbol variant");

    StringRef VariantName = getLexer().getTok().getIdentifier();
    auto Variant =
        StringSwitch<BedrockOperand::ImmVariantKind>(VariantName.lower())
            .Case("abs64", BedrockOperand::ImmAbs64)
            .Case("pcrel32", BedrockOperand::ImmPCRel32)
            .Default(BedrockOperand::ImmNoVariant);
    if (Variant == BedrockOperand::ImmNoVariant)
      return Error(getLexer().getTok().getLoc(),
                   "invalid Bedrock symbol variant");

    EndLoc = getLexer().getTok().getEndLoc();
    getLexer().Lex();

    MCSymbol *Symbol = IsQuoted
                           ? getParser().getContext().parseSymbol(SymbolName)
                           : getParser().getContext().getOrCreateSymbol(
                                 SymbolName);
    const MCExpr *Expr =
        MCSymbolRefExpr::create(Symbol, getParser().getContext());
    Operands.push_back(
        BedrockOperand::createImm(Expr, StartLoc, EndLoc, Variant));
    return false;
  }

  if (getLexer().is(AsmToken::Integer) || getLexer().is(AsmToken::Minus) ||
      getLexer().is(AsmToken::Plus) || getLexer().is(AsmToken::Identifier) ||
      getLexer().is(AsmToken::String)) {
    const MCExpr *Expr = nullptr;
    StartLoc = getLexer().getTok().getLoc();
    if (getParser().parseExpression(Expr))
      return true;
    EndLoc = getLexer().getTok().getLoc();
    Operands.push_back(BedrockOperand::createImm(Expr, StartLoc, EndLoc));
    return false;
  }

  return true;
}

bool BedrockAsmParser::parseMemoryOperand(OperandVector &Operands) {
  SMLoc StartLoc = getLexer().getTok().getLoc();
  getLexer().Lex();

  BedrockOperand::MemBaseKind BaseKind = BedrockOperand::MemAbs;
  unsigned BaseReg = 0;
  const MCExpr *Disp = nullptr;
  bool HasDisp = false;
  BedrockOperand::MemUpdateKind BaseUpdate = BedrockOperand::MemNoUpdate;
  bool HasSegment = false;
  unsigned Segment = 0;
  bool HasIndex = false;
  unsigned IndexReg = 0;
  BedrockOperand::MemUpdateKind IndexUpdate = BedrockOperand::MemNoUpdate;

  auto ParseAutoUpdateReg = [&](unsigned &RegNo,
                                BedrockOperand::MemUpdateKind &Update,
                                bool &Matched) -> bool {
    Matched = false;
    Update = BedrockOperand::MemNoUpdate;

    bool IsPreDec = false;
    if (getLexer().is(AsmToken::Minus) &&
        getLexer().peekTok().is(AsmToken::Minus)) {
      getLexer().Lex();
      getLexer().Lex();
      IsPreDec = true;
    }

    MCRegister Reg;
    SMLoc RegStart;
    SMLoc RegEnd;
    ParseStatus RegStatus = tryParseRegister(Reg, RegStart, RegEnd);
    if (!RegStatus.isSuccess()) {
      if (IsPreDec)
        return true;
      return false;
    }

    if (!getRegNo(Reg, RegNo))
      return true;

    Matched = true;
    if (IsPreDec) {
      Update = BedrockOperand::MemPreDec;
      return false;
    }

    if (getLexer().is(AsmToken::Plus) &&
        getLexer().peekTok().is(AsmToken::Plus)) {
      getLexer().Lex();
      getLexer().Lex();
      Update = BedrockOperand::MemPostInc;
    }

    return false;
  };

  auto ParseDisplacement = [&](bool IsMinus, SMLoc SignLoc) -> bool {
    if (HasDisp)
      return Error(getLexer().getLoc(),
                   "multiple displacements in memory operand");

    const MCExpr *Expr = nullptr;
    if (getParser().parseExpression(Expr))
      return true;
    if (IsMinus)
      Expr = MCUnaryExpr::createMinus(Expr, getParser().getContext(), SignLoc);
    Disp = Expr;
    HasDisp = true;
    return false;
  };

  auto ParseIndexTerm = [&](bool &Matched) -> bool {
    Matched = false;
    BedrockOperand::MemUpdateKind Update;
    if (ParseAutoUpdateReg(IndexReg, Update, Matched))
      return true;
    if (!Matched)
      return false;

    if (HasIndex)
      return Error(getLexer().getLoc(), "multiple indexes in memory operand");

    HasIndex = true;
    IndexUpdate = Update;
    return false;
  };

  if (getLexer().is(AsmToken::Identifier) &&
      getLexer().peekTok().is(AsmToken::Colon)) {
    StringRef Name = getLexer().getTok().getIdentifier();
    if (getSRegNo(Name.lower(), Segment)) {
      HasSegment = true;
      getLexer().Lex();
      getLexer().Lex();
    }
  }

  if (HasSegment && getLexer().is(AsmToken::Integer)) {
    if (getLexer().getTok().getIntVal() == 0) {
      BaseKind = BedrockOperand::MemZero;
      getLexer().Lex();
    } else {
      BaseKind = BedrockOperand::MemZero;
      if (ParseDisplacement(/*IsMinus=*/false, SMLoc()))
        return true;
    }
  } else if (!HasSegment && getLexer().is(AsmToken::Integer) &&
             getLexer().getTok().getIntVal() == 0 &&
             getLexer().peekTok().is(AsmToken::Plus)) {
    BaseKind = BedrockOperand::MemZero;
    getLexer().Lex();
  } else if (getLexer().is(AsmToken::Identifier)) {
    StringRef Name = getLexer().getTok().getIdentifier();
    std::string Lower = Name.lower();
    if (Lower == "sp" || Lower == "pc") {
      BaseKind = Lower == "sp" ? BedrockOperand::MemSP : BedrockOperand::MemPC;
      getLexer().Lex();
    } else {
      bool Matched = false;
      if (ParseAutoUpdateReg(BaseReg, BaseUpdate, Matched))
        return true;
      if (Matched) {
        BaseKind = BedrockOperand::MemReg;
      } else if (HasSegment) {
        BaseKind = BedrockOperand::MemZero;
        if (ParseDisplacement(/*IsMinus=*/false, SMLoc()))
          return true;
      } else {
        BaseKind = BedrockOperand::MemAbs;
        if (ParseDisplacement(/*IsMinus=*/false, SMLoc()))
          return true;
      }
    }
  } else if (getLexer().is(AsmToken::Minus) &&
             getLexer().peekTok().is(AsmToken::Minus)) {
    bool Matched = false;
    if (ParseAutoUpdateReg(BaseReg, BaseUpdate, Matched))
      return true;
    if (!Matched)
      return true;
    BaseKind = BedrockOperand::MemReg;
  } else {
    BaseKind = HasSegment ? BedrockOperand::MemZero : BedrockOperand::MemAbs;
    if (ParseDisplacement(/*IsMinus=*/false, SMLoc()))
      return true;
  }

  while (getLexer().is(AsmToken::Plus) || getLexer().is(AsmToken::Minus)) {
    bool IsMinus = getLexer().is(AsmToken::Minus);
    SMLoc SignLoc = getLexer().getTok().getLoc();
    getLexer().Lex();
    if (!IsMinus) {
      bool MatchedIndex = false;
      if (ParseIndexTerm(MatchedIndex))
        return true;
      if (MatchedIndex)
        continue;
    }

    if (ParseDisplacement(IsMinus, SignLoc))
      return true;
  }

  SMLoc EndLoc = getLexer().getTok().getEndLoc();
  if (parseToken(AsmToken::RBrac, "expected ']'"))
    return true;

  Operands.push_back(BedrockOperand::createMem(
      BaseKind, BaseReg, Disp, HasDisp, StartLoc, EndLoc, BaseUpdate,
      HasSegment, Segment, HasIndex, IndexReg, IndexUpdate));
  return false;
}

bool BedrockAsmParser::parseLengthAnnotation(OperandVector &Operands) {
  SMLoc ColonLoc = getLexer().getLoc();
  getLexer().Lex();
  if (!getLexer().is(AsmToken::Identifier) ||
      !getLexer().getTok().getIdentifier().equals_insensitive("len"))
    return Error(getLexer().getLoc(), "expected LEN after ':'");
  getLexer().Lex();
  if (!getLexer().is(AsmToken::Integer))
    return Error(getLexer().getLoc(), "expected instruction length");

  int64_t RequestedLength = getLexer().getTok().getIntVal();
  SMLoc LengthLoc = getLexer().getTok().getLoc();
  SMLoc LengthEndLoc = getLexer().getTok().getEndLoc();
  getLexer().Lex();
  if (RequestedLength < 3 || RequestedLength > BedrockISA::MaxInstructionBytes)
    return Error(LengthLoc, "instruction length must be between 3 and 17");

  SmallVector<std::unique_ptr<MCParsedAsmOperand>, 16> PaddingOperands;
  bool HasExplicitPadding = false;
  while (parseOptionalToken(AsmToken::Comma)) {
    HasExplicitPadding = true;
    int64_t Byte = -1;
    SMLoc ByteLoc = getLexer().getLoc();
    SMLoc ByteEndLoc = getLexer().getTok().getEndLoc();
    if (getLexer().is(AsmToken::Integer)) {
      Byte = getLexer().getTok().getIntVal();
    } else if (getLexer().is(AsmToken::Identifier)) {
      StringRef Name = getLexer().getTok().getIdentifier();
      if (Name.equals_insensitive("illegal"))
        Byte = 0;
      else if (Name.equals_insensitive("nop"))
        Byte = 1;
    }
    if (Byte < 0 || Byte > 255)
      return Error(ByteLoc,
                   "padding byte must be ILLEGAL, NOP, or an integer from 0 "
                   "through 255");
    PaddingOperands.push_back(BedrockOperand::createImm(
        MCConstantExpr::create(Byte, getParser().getContext()), ByteLoc,
        ByteEndLoc));
    getLexer().Lex();
  }

  SmallVector<std::unique_ptr<MCParsedAsmOperand>, 16> BodyOperands;
  for (auto &Operand : Operands)
    BodyOperands.push_back(std::move(Operand));
  Operands.clear();
  Operands.push_back(BedrockOperand::createToken("__len", ColonLoc));
  Operands.push_back(BedrockOperand::createImm(
      MCConstantExpr::create(RequestedLength, getParser().getContext()),
      LengthLoc, LengthEndLoc));
  int64_t PaddingCount =
      HasExplicitPadding ? static_cast<int64_t>(PaddingOperands.size()) : -1;
  Operands.push_back(BedrockOperand::createImm(
      MCConstantExpr::create(PaddingCount, getParser().getContext()), ColonLoc,
      ColonLoc));
  for (auto &Operand : PaddingOperands)
    Operands.push_back(std::move(Operand));
  for (auto &Operand : BodyOperands)
    Operands.push_back(std::move(Operand));
  return false;
}

bool BedrockAsmParser::isLabel(AsmToken &Token) {
  const AsmToken &Next = getLexer().peekTok();
  if (!Next.is(AsmToken::Identifier) ||
      !Next.getIdentifier().equals_insensitive("len"))
    return true;

  StringRef Name = Token.getIdentifier();
  return llvm::none_of(BedrockMC::scalarEncodingForms(),
                       [&](const BedrockMC::ScalarEncodingForm &Form) {
                         return Form.OperandCount == 0 &&
                                Name.equals_insensitive(Form.Mnemonic);
                       });
}

bool BedrockAsmParser::parseInstruction(ParseInstructionInfo &Info,
                                        StringRef Name, SMLoc NameLoc,
                                        OperandVector &Operands) {
  std::string Mnemonic = Name.lower();
  SMLoc MnemonicLoc = NameLoc;

  canonicalizeConditionMnemonic(Mnemonic);

  if (Mnemonic == "lea")
    Mnemonic = "lea.q";

  Operands.push_back(BedrockOperand::createToken(Mnemonic, MnemonicLoc));

  if (isAtomicOrderMnemonic(Mnemonic) && parseOptionalToken(AsmToken::Slash)) {
    if (!getLexer().is(AsmToken::Identifier))
      return Error(getLexer().getLoc(), "expected atomic memory order");

    unsigned OrderNo;
    SMLoc OrderLoc = getLexer().getTok().getLoc();
    StringRef OrderName = getLexer().getTok().getIdentifier();
    if (!getAtomicOrderNo(OrderName, OrderNo))
      return Error(OrderLoc, "invalid atomic memory order");

    Operands.push_back(BedrockOperand::createImm(
        MCConstantExpr::create(OrderNo, getParser().getContext()), OrderLoc,
        getLexer().getTok().getEndLoc()));
    getLexer().Lex();
  }

  if (getLexer().is(AsmToken::EndOfStatement))
    return false;

  if (getLexer().is(AsmToken::Colon)) {
    if (parseLengthAnnotation(Operands))
      return true;
    if (getLexer().isNot(AsmToken::EndOfStatement))
      return Error(getLexer().getLoc(), "unexpected token");
    getParser().Lex();
    return false;
  }

  if (parseOperand(Operands))
    return Error(getLexer().getLoc(), "expected operand");

  while (parseOptionalToken(AsmToken::Comma)) {
    if (parseOperand(Operands))
      return Error(getLexer().getLoc(), "expected operand");
  }

  if (getLexer().is(AsmToken::Colon) && parseLengthAnnotation(Operands))
    return true;

  if (getLexer().isNot(AsmToken::EndOfStatement)) {
    SMLoc Loc = getLexer().getLoc();
    getParser().eatToEndOfStatement();
    return Error(Loc, "unexpected token");
  }

  getParser().Lex();
  return false;
}

extern "C" LLVM_ABI LLVM_EXTERNAL_VISIBILITY void
LLVMInitializeBedrockAsmParser() {
  RegisterMCAsmParser<BedrockAsmParser> X(getTheBedrockTarget());
}

#define GET_REGISTER_MATCHER
#define GET_MATCHER_IMPLEMENTATION
#include "BedrockGenAsmMatcher.inc"
