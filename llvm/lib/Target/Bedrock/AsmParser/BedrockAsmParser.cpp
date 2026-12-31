//===-- BedrockAsmParser.cpp - Parse Bedrock assembly ---------------------===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//

#include "MCTargetDesc/BedrockBaseInfo.h"
#include "MCTargetDesc/BedrockMCTargetDesc.h"
#include "TargetInfo/BedrockTargetInfo.h"
#include "llvm/ADT/StringExtras.h"
#include "llvm/ADT/StringSwitch.h"
#include "llvm/MC/MCAsmInfo.h"
#include "llvm/MC/MCContext.h"
#include "llvm/MC/MCExpr.h"
#include "llvm/MC/MCInst.h"
#include "llvm/MC/MCInstrInfo.h"
#include "llvm/MC/MCParser/AsmLexer.h"
#include "llvm/MC/MCParser/MCParsedAsmOperand.h"
#include "llvm/MC/MCParser/MCTargetAsmParser.h"
#include "llvm/MC/MCRegisterInfo.h"
#include "llvm/MC/MCStreamer.h"
#include "llvm/MC/MCSubtargetInfo.h"
#include "llvm/MC/TargetRegistry.h"
#include "llvm/Support/Casting.h"
#include "llvm/Support/Compiler.h"
#include <variant>

using namespace llvm;

namespace {

class BedrockOperand : public MCParsedAsmOperand {
public:
  struct Token {
    StringRef Text;
  };
  struct Condition {
    unsigned Number;
  };
  struct Order {
    unsigned Number;
  };
  struct GPRPair {
    unsigned Number;
  };
  struct FPRPair {
    unsigned Number;
  };
  struct PRPair {
    unsigned Number;
  };
  /// A floating-point value that an integer without a size cannot be.
  struct Float {
    /// A floating constant without its sign, or an encoding.
    std::variant<StringRef, uint64_t> Value;
    bool IsNegative = false;
    /// The format that the text gives, or 0.
    unsigned Bits = 0;
  };
  struct EA {
    MCRegister Segment;
    MCRegister Base;
    MCRegister Index;
    unsigned Mode = 0;
    const MCExpr *Displacement = nullptr;
    /// What the text multiplies the index by: bytes, or a VariableScale.
    int64_t Scale = 0;
  };
  struct Immediate {
    const MCExpr *Expr;
    /// The size of the payload, if the text gives it.
    unsigned Bytes = 0;
  };

private:
  /// The MCInst is the body of a repeat.
  std::variant<Token, MCRegister, Immediate, EA, Condition, Order,
               GPRPair, FPRPair, PRPair, Float, const MCInst *>
      Value;
  SMLoc Start, End;

public:
  template <typename T>
  BedrockOperand(T Value, SMLoc Start, SMLoc End)
      : Value(Value), Start(Start), End(End) {}

  bool isToken() const override { return std::holds_alternative<Token>(Value); }
  bool isReg() const override {
    return std::holds_alternative<MCRegister>(Value);
  }
  bool isImm() const override {
    return std::holds_alternative<Immediate>(Value);
  }
  bool isMem() const override { return std::holds_alternative<EA>(Value); }
  /// The address of an access whose size is the scale.
  template <unsigned Scale> bool isEA() const {
    const auto *E = std::get_if<EA>(&Value);
    return E && (!E->Index || E->Scale == Scale);
  }
  bool isOrder() const { return std::holds_alternative<Order>(Value); }
  bool isGPRPair() const { return std::holds_alternative<GPRPair>(Value); }
  bool isFPRPair() const { return std::holds_alternative<FPRPair>(Value); }
  bool isPRPair() const { return std::holds_alternative<PRPair>(Value); }

  bool isRepeatBody() const {
    return std::holds_alternative<const MCInst *>(Value);
  }

  StringRef getToken() const { return std::get<Token>(Value).Text; }
  MCRegister getReg() const override { return std::get<MCRegister>(Value); }

  SMLoc getStartLoc() const override { return Start; }
  SMLoc getEndLoc() const override { return End; }

  const MCExpr *getExpr() const { return std::get<Immediate>(Value).Expr; }
  /// The size of the payload that the text gives, or 0.
  unsigned getPayloadBytes() const {
    return isImm() ? std::get<Immediate>(Value).Bytes : 0;
  }

  /// The value, if the operand is an immediate that is known now.
  std::optional<int64_t> getConstant() const {
    if (isImm())
      if (const auto *C = dyn_cast<MCConstantExpr>(getExpr()))
        return C->getValue();
    return std::nullopt;
  }
  bool isSymbolic() const { return isImm() && !getConstant(); }

  /// An immediate that a payload of Bits holds, for an operation on Width bits.
  template <unsigned Bits, unsigned Width> bool isPayloadImm() const {
    if (!isPayloadOf<Bits>())
      return false;
    if (std::optional<int64_t> C = getConstant()) {
      if (!isIntN(Width, *C) && !isUIntN(Width, *C))
        return false;
      return isIntN(Bits, SignExtend64(*C, Width));
    }
    if (!isImm())
      return false;
    unsigned Bytes =
        BedrockII::getSpecifierBits(BedrockMC::getSpecifier(getExpr())) / 8;
    if (!Bytes && getPayloadBytes())
      return true;
    return Bits == (Bytes ? 8 * Bytes : std::min(Width, 32u));
  }

  /// If the text does not ask for a payload of another size.
  template <unsigned Bits> bool isPayloadOf() const {
    return !getPayloadBytes() || 8 * getPayloadBytes() == Bits;
  }
  template <unsigned Bits> bool isPayloadUImm() const {
    std::optional<int64_t> C = getConstant();
    return C && isPayloadOf<Bits>() && isUIntN(Bits, *C);
  }

  /// The payload of Bits that gives a floating-point value to an operation on
  /// values of Width bits.
  std::optional<uint64_t> getFloatPayload(unsigned Bits, unsigned Width) const {
    Float F;
    if (std::optional<int64_t> C = getConstant()) {
      if (getPayloadBytes())
        return std::nullopt;
      F.Value = uint64_t(*C);
    } else if (const auto *Given = std::get_if<Float>(&this->Value)) {
      F = *Given;
    } else {
      return std::nullopt;
    }
    if (F.Bits && F.Bits != Bits)
      return std::nullopt;
    const unsigned ValueBits = F.Bits ? F.Bits : Width;
    uint64_t Encoding;
    if (const auto *Text = std::get_if<StringRef>(&F.Value)) {
      APFloat Number(BedrockMC::getFloatFormat(ValueBits));
      Expected<APFloat::opStatus> Status =
          Number.convertFromString(*Text, APFloat::rmNearestTiesToEven);
      if (errorToBool(Status.takeError()))
        return std::nullopt;
      if (F.IsNegative)
        Number.changeSign();
      Encoding = Number.bitcastToAPInt().getZExtValue();
    } else {
      Encoding = std::get<uint64_t>(F.Value);
      if (!isUIntN(ValueBits, Encoding))
        return std::nullopt;
    }
    return BedrockMC::narrowFloat(Encoding, ValueBits, Bits);
  }
  template <unsigned Bits, unsigned Width> bool isFloatPayload() const {
    return getFloatPayload(Bits, Width).has_value();
  }

  /// An immediate in the opcode.
  template <unsigned Bits, unsigned Least> bool isUImm() const {
    std::optional<int64_t> C = getConstant();
    return C && !getPayloadBytes() && isUIntN(Bits, *C) && *C >= int64_t(Least);
  }

  bool isPageLevel() const {
    std::optional<int64_t> C = getConstant();
    return C && !getPayloadBytes() && *C >= 1 && *C <= 4;
  }

  /// A symbol starts in the narrowest payload that there is. Relaxation makes it
  /// wider.
  template <unsigned Bits> bool isRel() const {
    std::optional<int64_t> C = getConstant();
    return isPayloadOf<Bits>() && (isSymbolic() || (C && isIntN(Bits, *C)));
  }
  /// A target in the opcode is never a symbol, which leaves the linker the
  /// length that it can take away.
  template <unsigned Bits> bool isRelField() const {
    std::optional<int64_t> C = getConstant();
    return C && !getPayloadBytes() && isInt<Bits>(*C);
  }

  template <unsigned Mask> bool isCond() const {
    const auto *C = std::get_if<Condition>(&Value);
    return C && (Mask >> C->Number) & 1;
  }

  void addRegOperands(MCInst &Inst, unsigned) const {
    Inst.addOperand(MCOperand::createReg(getReg()));
  }
  static void addExpr(MCInst &Inst, const MCExpr *Expr) {
    if (const auto *C = dyn_cast_or_null<MCConstantExpr>(Expr))
      Inst.addOperand(MCOperand::createImm(C->getValue()));
    else if (Expr)
      Inst.addOperand(MCOperand::createExpr(Expr));
    else
      Inst.addOperand(MCOperand::createImm(0));
  }
  void addImmOperands(MCInst &Inst, unsigned) const {
    addExpr(Inst, getExpr());
  }
  void addCondOperands(MCInst &Inst, unsigned) const {
    Inst.addOperand(MCOperand::createImm(std::get<Condition>(Value).Number));
  }
  void addRepeatBodyOperands(MCInst &Inst, unsigned) const {
    Inst.addOperand(MCOperand::createInst(std::get<const MCInst *>(Value)));
  }
  void addOrderOperands(MCInst &Inst, unsigned) const {
    Inst.addOperand(MCOperand::createImm(std::get<Order>(Value).Number));
  }
  void addGPRPairOperands(MCInst &Inst, unsigned) const {
    Inst.addOperand(MCOperand::createImm(std::get<GPRPair>(Value).Number));
  }
  void addFPRPairOperands(MCInst &Inst, unsigned) const {
    Inst.addOperand(MCOperand::createImm(std::get<FPRPair>(Value).Number));
  }
  void addPRPairOperands(MCInst &Inst, unsigned) const {
    Inst.addOperand(MCOperand::createImm(std::get<PRPair>(Value).Number));
  }
  template <unsigned Bits, unsigned Width>
  void addFloatPayloadOperands(MCInst &Inst, unsigned) const {
    Inst.addOperand(MCOperand::createImm(*getFloatPayload(Bits, Width)));
  }
  static void addEA(MCInst &Inst, const EA &E) {
    Inst.addOperand(MCOperand::createReg(E.Segment));
    Inst.addOperand(MCOperand::createReg(E.Base));
    Inst.addOperand(MCOperand::createReg(E.Index));
    Inst.addOperand(MCOperand::createImm(E.Mode));
    addExpr(Inst, E.Displacement);
  }
  void addEAOperands(MCInst &Inst, unsigned) const {
    addEA(Inst, std::get<EA>(Value));
  }

  void print(raw_ostream &OS, const MCAsmInfo &MAI) const override {
    if (isToken())
      OS << getToken();
    else if (isReg())
      OS << "register " << getReg().id();
    else if (isImm())
      MAI.printExpr(OS, *getExpr());
    else
      OS << "operand " << Value.index();
  }
};

class BedrockAsmParser : public MCTargetAsmParser {
  /// What LEN before an instruction asks for.
  struct Length {
    SMLoc Loc;
    unsigned Bytes = 0;
  };
  /// What the operands of an instruction do not hold.
  struct Statement {
    std::optional<Length> Len;
    /// The operands before this one are parts of the mnemonic.
    unsigned NumMnemonicParts = 0;
  };
  /// The instruction between parseInstruction and matchAndEmitInstruction.
  Statement Current;
  /// If the matcher leaves out the forms that have no length field.
  bool NeedsExtendedForm = false;

  enum BedrockMatchResultTy { Match_NoExtendedForm = FIRST_TARGET_MATCH_RESULT_TY };

#define GET_ASSEMBLER_HEADER
#include "BedrockGenAsmMatcher.inc"

public:
  BedrockAsmParser(const MCSubtargetInfo &STI, MCAsmParser &Parser,
                   const MCInstrInfo &MII, const MCTargetOptions &Options)
      : MCTargetAsmParser(Options, STI, MII) {
    MCAsmParserExtension::Initialize(Parser);
    setAvailableFeatures(ComputeAvailableFeatures(STI.getFeatureBits()));
  }

  bool parseRegister(MCRegister &Reg, SMLoc &Start, SMLoc &End) override;
  ParseStatus tryParseRegister(MCRegister &Reg, SMLoc &Start,
                               SMLoc &End) override;
  bool parseInstruction(ParseInstructionInfo &Info, StringRef Name,
                        SMLoc NameLoc, OperandVector &Operands) override;
  bool matchAndEmitInstruction(SMLoc IDLoc, unsigned &Opcode,
                               OperandVector &Operands, MCStreamer &Out,
                               uint64_t &ErrorInfo,
                               bool MatchingInlineAsm) override;
  unsigned validateTargetOperandClass(MCParsedAsmOperand &Op,
                                      unsigned Class) override;
  unsigned checkTargetMatchPredicate(MCInst &Inst) override {
    return NeedsExtendedForm && !BedrockII::isExtended(MII.get(Inst.getOpcode()))
               ? unsigned(Match_NoExtendedForm)
               : unsigned(Match_Success);
  }

private:
  const MCRegisterInfo &getMRI() { return *getContext().getRegisterInfo(); }

  bool parseMnemonic(StringRef Name, SMLoc Loc, OperandVector &Operands);
  bool parseOperand(StringRef Name, OperandVector &Operands);
  bool parseEA(OperandVector &Operands);
  bool parseElementAddress(OperandVector &Operands);
  bool parseRepeatBody(OperandVector &Operands);
  bool parseExpression(const MCExpr *&Expr, SMLoc &End);
  bool parsePayloadSize(unsigned &Bytes, SMLoc &End);
  bool parseFloatFormat(unsigned &Bits, SMLoc &End);
  bool parseFloatConstant(OperandVector &Operands);
  bool parseLength(Length &Len);
  bool parseStatement(StringRef Name, SMLoc NameLoc, OperandVector &Operands,
                      Statement &S);
  bool applyLength(MCInst &Inst, const Length &Len);
  bool matchStatement(SMLoc Loc, OperandVector &Operands, const Statement &S,
                      MCInst &Inst, uint64_t &ErrorInfo,
                      bool MatchingInlineAsm);

  MCRegister getRegister(const AsmToken &Token) const {
    if (Token.isNot(AsmToken::Identifier))
      return MCRegister();
    return MatchBedrockRegisterName(Token.getIdentifier().lower());
  }
  bool isGeneral(MCRegister Reg) {
    return getMRI().getRegClass(Bedrock::GPR64RegClassID).contains(Reg);
  }
};

} // end anonymous namespace

#define GET_MNEMONIC_CHECKER
#define GET_MATCHER_IMPLEMENTATION
#include "BedrockGenAsmMatcher.inc"

ParseStatus BedrockAsmParser::tryParseRegister(MCRegister &Reg, SMLoc &Start,
                                               SMLoc &End) {
  Reg = getRegister(getTok());
  if (!Reg)
    return ParseStatus::NoMatch;
  Start = getTok().getLoc();
  End = getTok().getEndLoc();
  Lex();
  return ParseStatus::Success;
}

bool BedrockAsmParser::parseRegister(MCRegister &Reg, SMLoc &Start,
                                     SMLoc &End) {
  if (!tryParseRegister(Reg, Start, End).isSuccess())
    return Error(getTok().getLoc(), "expected a register");
  return false;
}

/// Split a mnemonic into the parts that the matcher knows. A condition is in the
/// middle of a mnemonic, and a memory order at its end.
bool BedrockAsmParser::parseMnemonic(StringRef Name, SMLoc Loc,
                                     OperandVector &Operands) {
  auto AddToken = [&](StringRef Text) {
    Operands.push_back(std::make_unique<BedrockOperand>(
        BedrockOperand::Token{Text}, Loc, Loc));
  };
  const FeatureBitset &Features = getAvailableFeatures();

  if (getTok().is(AsmToken::Slash)) {
    Lex();
    std::optional<unsigned> Order;
    if (getTok().is(AsmToken::Identifier))
      Order = BedrockMC::parseOrderName(getTok().getIdentifier().lower());
    if (!Order)
      return Error(getTok().getLoc(), "expected a memory order");
    AddToken(getContext().allocateString((Name + "/").str()));
    Operands.push_back(std::make_unique<BedrockOperand>(
        BedrockOperand::Order{*Order}, getTok().getLoc(), getTok().getEndLoc()));
    Lex();
    return false;
  }

  // The condition T has no name in REP.
  if (Name == "rep") {
    AddToken(Name);
    Operands.push_back(std::make_unique<BedrockOperand>(
        BedrockOperand::Condition{BedrockMC::COND_T}, Loc, Loc));
    return false;
  }

  if (!BedrockCheckMnemonic(Name, Features, 0)) {
    auto [Stem, Suffix] = Name.split('.');
    // DJMP and IJMP are DJcc and IJcc with the condition T.
    if (Stem == "djmp" || Stem == "ijmp") {
      AddToken(Stem.take_front(2));
      Operands.push_back(std::make_unique<BedrockOperand>(
          BedrockOperand::Condition{BedrockMC::COND_T}, Loc, Loc));
      if (Stem.size() != Name.size())
        AddToken(Name.drop_front(Stem.size()));
      return false;
    }
    for (unsigned Length = std::min<size_t>(3, Stem.size()); Length; --Length) {
      StringRef Rest = Stem.drop_back(Length);
      StringRef CondName = Stem.take_back(Length);
      std::optional<unsigned> Cond =
          Rest == "vfcmp" ? BedrockMC::parseFloatCondName(CondName)
                          : BedrockMC::parseCondName(CondName);
      if (!Cond || !BedrockCheckMnemonic(Rest, Features, 0))
        continue;
      AddToken(Rest);
      Operands.push_back(std::make_unique<BedrockOperand>(
          BedrockOperand::Condition{*Cond}, Loc, Loc));
      if (Stem.size() != Name.size())
        AddToken(Name.drop_front(Stem.size()));
      return false;
    }
  }
  AddToken(Name);
  return false;
}

bool BedrockAsmParser::parseInstruction(ParseInstructionInfo &Info,
                                        StringRef Name, SMLoc NameLoc,
                                        OperandVector &Operands) {
  return parseStatement(Name, NameLoc, Operands, Current) || parseEOL();
}

/// [LEN n,] mnemonic operands, up to the end of the line. The first name of the
/// statement is Name.
bool BedrockAsmParser::parseStatement(StringRef Name, SMLoc NameLoc,
                                      OperandVector &Operands, Statement &S) {
  S = Statement();
  if (Name.equals_insensitive("len")) {
    if (parseLength(S.Len.emplace(Length())))
      return true;
    NameLoc = getTok().getLoc();
    if (getParser().parseIdentifier(Name))
      return Error(NameLoc, "expected an instruction");
  }
  StringRef Lower = getContext().allocateString(Name.lower());
  if (parseMnemonic(Lower, NameLoc, Operands))
    return true;
  S.NumMnemonicParts = Operands.size();

  if (getTok().is(AsmToken::EndOfStatement))
    return false;
  do {
    if (parseOperand(Lower, Operands))
      return true;
  } while (parseOptionalToken(AsmToken::Comma));
  return false;
}

/// The body of a repeat, which is a statement of its own up to the end of the
/// line.
bool BedrockAsmParser::parseRepeatBody(OperandVector &Operands) {
  SMLoc Start = getTok().getLoc();
  StringRef Name;
  if (getParser().parseIdentifier(Name))
    return Error(Start, "expected an instruction");

  SmallVector<std::unique_ptr<MCParsedAsmOperand>, 8> BodyOperands;
  Statement S;
  if (parseStatement(Name, Start, BodyOperands, S))
    return true;

  MCInst *Body = getContext().createMCInst();
  uint64_t ErrorInfo;
  if (matchStatement(Start, BodyOperands, S, *Body, ErrorInfo,
                     /*MatchingInlineAsm=*/false))
    return true;
  Operands.push_back(std::make_unique<BedrockOperand>(
      static_cast<const MCInst *>(Body), Start, getTok().getLoc()));
  return false;
}

bool BedrockAsmParser::parseOperand(StringRef Name, OperandVector &Operands) {
  SMLoc Start = getTok().getLoc();
  MCRegister Reg;
  SMLoc End;
  if (getTok().is(AsmToken::LBrac))
    return Name.starts_with("vgather.") || Name.starts_with("vscatter.")
               ? parseElementAddress(Operands)
               : parseEA(Operands);
  // The mnemonic, the condition and the counter come before the body.
  if (Operands.size() == 3 &&
      static_cast<BedrockOperand &>(*Operands[0]).getToken() == "rep")
    return parseRepeatBody(Operands);
  if (tryParseRegister(Reg, Start, End).isSuccess()) {
    Operands.push_back(std::make_unique<BedrockOperand>(Reg, Start, End));
    return false;
  }

  if (getTok().is(AsmToken::Identifier)) {
    auto AddPair = [&](auto Pair) {
      End = getTok().getEndLoc();
      Lex();
      Operands.push_back(std::make_unique<BedrockOperand>(Pair, Start, End));
      return false;
    };
    StringRef Pair = getTok().getIdentifier();
    if (std::optional<unsigned> Number = BedrockMC::parseGPRPairName(Pair))
      return AddPair(BedrockOperand::GPRPair{*Number});
    if (std::optional<unsigned> Number = BedrockMC::parseFPRPairName(Pair))
      return AddPair(BedrockOperand::FPRPair{*Number});
    if (std::optional<unsigned> Number = BedrockMC::parsePRPairName(Pair))
      return AddPair(BedrockOperand::PRPair{*Number});
  }

  // The names of the control registers mean something only where there is one.
  if (getTok().is(AsmToken::Identifier) && (Name == "rdcr" || Name == "wrcr")) {
    int Selector = StringSwitch<int>(getTok().getIdentifier())
#define BEDROCK_CONTROL_REGISTER(NAME, SELECTOR) .CaseLower(#NAME, SELECTOR)
#include "llvm/BinaryFormat/BedrockGenForms.def"
                       .Default(-1);
    if (Selector < 0)
      return Error(Start, "expected a control register");
    End = getTok().getEndLoc();
    Lex();
    Operands.push_back(std::make_unique<BedrockOperand>(
        BedrockOperand::Immediate{
            MCConstantExpr::create(Selector, getContext())},
        Start, End));
    return false;
  }

  bool HasSign = getTok().is(AsmToken::Minus) || getTok().is(AsmToken::Plus);
  if (getTok().is(AsmToken::Real) ||
      (HasSign && getLexer().peekTok().is(AsmToken::Real)))
    return parseFloatConstant(Operands);

  switch (getTok().getKind()) {
  case AsmToken::Error:
    return Error(getLexer().getErrLoc(), getLexer().getErr());
  case AsmToken::Identifier:
  case AsmToken::String:
  case AsmToken::Integer:
  case AsmToken::Minus:
  case AsmToken::Plus:
  case AsmToken::Tilde:
  case AsmToken::Dot:
    break;
  default:
    return Error(Start, "expected operand");
  }
  BedrockOperand::Immediate Imm;
  if (parseExpression(Imm.Expr, End))
    return true;
  unsigned FormatBits = 0;
  if (parseFloatFormat(FormatBits, End))
    return true;
  if (FormatBits) {
    const auto *C = dyn_cast<MCConstantExpr>(Imm.Expr);
    if (!C)
      return Error(Start, "expected the encoding of a floating-point value");
    Operands.push_back(std::make_unique<BedrockOperand>(
        BedrockOperand::Float{uint64_t(C->getValue()), false, FormatBits},
        Start, End));
    return false;
  }
  if (parsePayloadSize(Imm.Bytes, End))
    return true;
  Operands.push_back(std::make_unique<BedrockOperand>(Imm, Start, End));
  return false;
}

/// An optional sign and terms with + or - between them. The general expressions
/// of the parser have operators of the same characters as ! and the scale.
bool BedrockAsmParser::parseExpression(const MCExpr *&Expr, SMLoc &End) {
  MCContext &Ctx = getContext();
  Expr = nullptr;
  do {
    SMLoc Loc = getTok().getLoc();
    bool IsNegative = getTok().is(AsmToken::Minus);
    if (IsNegative || getTok().is(AsmToken::Plus))
      Lex();
    const MCExpr *Term;
    if (getParser().parsePrimaryExpr(Term, End, nullptr))
      return true;
    if (Expr)
      Expr = IsNegative ? MCBinaryExpr::createSub(Expr, Term, Ctx)
                        : MCBinaryExpr::createAdd(Expr, Term, Ctx, Loc);
    else
      Expr = IsNegative ? MCUnaryExpr::createMinus(Term, Ctx, Loc) : Term;
  } while (getTok().is(AsmToken::Plus) || getTok().is(AsmToken::Minus));

  int64_t Value;
  if (Expr->evaluateAsAbsolute(Value))
    Expr = MCConstantExpr::create(Value, Ctx);
  return false;
}

/// ! and the format of a floating-point payload, if they are there.
bool BedrockAsmParser::parseFloatFormat(unsigned &Bits, SMLoc &End) {
  if (getTok().isNot(AsmToken::Exclaim))
    return false;
  AsmToken Format = getLexer().peekTok();
  if (Format.isNot(AsmToken::Identifier))
    return false;
  Bits = StringSwitch<unsigned>(Format.getIdentifier())
             .CaseLower("h", 16)
             .CaseLower("s", 32)
             .CaseLower("d", 64)
             .Default(0);
  if (!Bits)
    return false;
  Lex();
  End = getTok().getEndLoc();
  Lex();
  return false;
}

/// An optional sign, a floating constant, and an optional format.
bool BedrockAsmParser::parseFloatConstant(OperandVector &Operands) {
  SMLoc Start = getTok().getLoc();
  BedrockOperand::Float Value;
  Value.IsNegative = getTok().is(AsmToken::Minus);
  if (getTok().isNot(AsmToken::Real))
    Lex();
  Value.Value = getTok().getString();
  SMLoc End = getTok().getEndLoc();
  Lex();
  if (parseFloatFormat(Value.Bits, End))
    return true;
  if (getTok().is(AsmToken::Exclaim))
    return TokError("expected the format of a floating-point value");
  Operands.push_back(std::make_unique<BedrockOperand>(Value, Start, End));
  return false;
}

/// ! and the size of a payload, if they are there.
bool BedrockAsmParser::parsePayloadSize(unsigned &Bytes, SMLoc &End) {
  if (!parseOptionalToken(AsmToken::Exclaim))
    return false;
  if (getTok().is(AsmToken::Identifier))
    Bytes = StringSwitch<unsigned>(getTok().getIdentifier())
                .CaseLower("b", 1)
                .CaseLower("w", 2)
                .CaseLower("l", 4)
                .CaseLower("q", 8)
                .Default(0);
  if (!Bytes)
    return TokError("expected the size of a payload");
  End = getTok().getEndLoc();
  Lex();
  return false;
}

bool BedrockAsmParser::parseEA(OperandVector &Operands) {
  using BedrockISA::EAUpdate;
  SMLoc Start = getTok().getLoc();
  Lex(); // [
  BedrockOperand::EA EA;
  EAUpdate Update = EAUpdate::None;

  auto IsPair = [&](AsmToken::TokenKind Kind) {
    AsmToken Next = getLexer().peekTok(false);
    return getTok().is(Kind) && Next.is(Kind) &&
           getTok().getEndLoc() == Next.getLoc();
  };
  // Parse a register with -- before it or ++ after it, if there is one.
  auto ParseRegister = [&](MCRegister &Reg, EAUpdate Increment,
                           EAUpdate Decrement) -> ParseStatus {
    SMLoc Loc = getTok().getLoc(), End;
    bool IsDecrement = IsPair(AsmToken::Minus);
    if (IsDecrement) {
      Lex();
      Lex();
    }
    if (!tryParseRegister(Reg, Loc, End).isSuccess())
      return IsDecrement ? Error(getTok().getLoc(), "expected a register")
                         : ParseStatus(ParseStatus::NoMatch);
    bool IsIncrement = IsPair(AsmToken::Plus);
    if (IsIncrement) {
      Lex();
      Lex();
    }
    if (!IsDecrement && !IsIncrement)
      return ParseStatus::Success;
    if ((IsDecrement && IsIncrement) || Update != EAUpdate::None)
      return Error(Loc, "an address changes one register, once");
    if (!isGeneral(Reg))
      return Error(Loc, "only a general register can change here");
    Update = IsDecrement ? Decrement : Increment;
    return ParseStatus::Success;
  };

  if (MCRegister Segment = getRegister(getTok());
      Segment && getLexer().peekTok().is(AsmToken::Colon)) {
    if (!getMRI().getRegClass(Bedrock::SREGRegClassID).contains(Segment))
      return TokError("expected a segment register");
    EA.Segment = Segment;
    Lex();
    Lex();
  }

  // The base.
  SMLoc BaseLoc = getTok().getLoc();
  ParseStatus Base = ParseRegister(EA.Base, EAUpdate::IncrementBase,
                                   EAUpdate::DecrementBase);
  if (Base.isFailure())
    return true;
  bool HasBase = Base.isSuccess();
  if (HasBase && !isGeneral(EA.Base) &&
      (EA.Segment || (EA.Base != Bedrock::SP && EA.Base != Bedrock::PC)))
    return Error(BaseLoc, "invalid base register");
  if (!HasBase && EA.Segment && getTok().is(AsmToken::Integer) &&
      getTok().getIntVal() == 0) {
    HasBase = true;
    Lex();
  }

  // The index. A sign that is not before a register is for the displacement.
  bool HasSum = HasBase && getTok().is(AsmToken::Plus);
  if (HasSum) {
    Lex();
    SMLoc IndexLoc = getTok().getLoc();
    ParseStatus Index = ParseRegister(EA.Index, EAUpdate::IncrementIndex,
                                      EAUpdate::DecrementIndex);
    if (Index.isFailure())
      return true;
    if (Index.isSuccess()) {
      if (!isGeneral(EA.Index))
        return Error(IndexLoc, "the index has to be a general register");
      if (parseToken(AsmToken::Star, "expected '*' and the scale of the index"))
        return true;
      if (getTok().is(AsmToken::Integer) && getTok().getIntVal() <= 16) {
        EA.Scale = getTok().getIntVal();
        // The bytes of so many vectors.
        if (EA.Scale >= 2 && EA.Scale <= 4 &&
            getLexer().peekTok().is(AsmToken::Star)) {
          Lex();
          Lex();
          if (getTok().isNot(AsmToken::Identifier) ||
              !getTok().getIdentifier().equals_insensitive("vbytes"))
            return TokError("expected 'vbytes'");
          EA.Scale += BedrockII::VBYTES - 1;
        }
      } else if (getTok().is(AsmToken::Identifier) &&
               getTok().getIdentifier().equals_insensitive("vbytes"))
        EA.Scale = BedrockII::VBYTES;
      else if (getTok().is(AsmToken::Identifier) &&
               getTok().getIdentifier().equals_insensitive("pbytes"))
        EA.Scale = BedrockII::PBYTES;
      else
        return TokError("expected the scale of the index");
      Lex();
      HasSum = getTok().is(AsmToken::Plus);
      if (HasSum)
        Lex();
    }
  }

  if (!HasBase || HasSum || getTok().is(AsmToken::Minus)) {
    SMLoc DisplacementEnd;
    unsigned Bytes = 0;
    if (parseExpression(EA.Displacement, DisplacementEnd) ||
        parsePayloadSize(Bytes, DisplacementEnd))
      return true;
    // A displacement of zero in the text has a payload.
    const auto *C = dyn_cast<MCConstantExpr>(EA.Displacement);
    if (Bytes)
      EA.Mode = BedrockII::makeEAMode(Update, Bytes, /*IsExact=*/true);
    else if (C && !C->getValue() && HasBase)
      EA.Mode = BedrockII::makeEAMode(Update, 1);
  }
  SMLoc End = getTok().getEndLoc();
  if (parseToken(AsmToken::RBrac, "expected ']'"))
    return true;
  EA.Mode |= static_cast<unsigned>(Update);

  // Without a segment, a sum with a general register is in DS.
  auto IsEncodable = [&] {
    MCInst Inst;
    BedrockOperand::addEA(Inst, EA);
    return BedrockMC::encodeEA(Inst, 0, getMRI()).has_value();
  };
  if (!IsEncodable()) {
    if (!EA.Segment && isGeneral(EA.Base))
      EA.Segment = Bedrock::DS;
    if (!IsEncodable())
      return Error(Start, "no addressing mode has these parts");
  }
  Operands.push_back(std::make_unique<BedrockOperand>(EA, Start, End));
  return false;
}

/// The address operand of a gather or a scatter, which is not an EA. Its parts are
/// operands, with the characters between them as tokens.
bool BedrockAsmParser::parseElementAddress(OperandVector &Operands) {
  auto AddToken = [&] {
    AsmToken Token = getTok();
    Operands.push_back(std::make_unique<BedrockOperand>(
        BedrockOperand::Token{Token.getString()}, Token.getLoc(),
        Token.getEndLoc()));
    Lex();
  };
  auto AddRegister = [&] {
    MCRegister Reg;
    SMLoc Start, End;
    if (parseRegister(Reg, Start, End))
      return true;
    Operands.push_back(std::make_unique<BedrockOperand>(Reg, Start, End));
    return false;
  };

  AddToken(); // [
  if (AddRegister())
    return true;
  if (getTok().is(AsmToken::Plus)) {
    AddToken();
    if (AddRegister())
      return true;
    if (getTok().is(AsmToken::Star)) {
      AddToken();
      if (getTok().isNot(AsmToken::Integer))
        return TokError("expected the scale of the index");
      AddToken();
      // The sign before the displacement is a part of it.
      if (getTok().is(AsmToken::Plus) || getTok().is(AsmToken::Minus)) {
        SMLoc Start = getTok().getLoc(), End;
        BedrockOperand::Immediate Imm;
        if (parseExpression(Imm.Expr, End) || parsePayloadSize(Imm.Bytes, End))
          return true;
        Operands.push_back(std::make_unique<BedrockOperand>(Imm, Start, End));
      }
    }
  }
  if (getTok().isNot(AsmToken::RBrac))
    return TokError("expected ']'");
  AddToken();
  return false;
}

static constexpr char LengthError[] =
    "LEN requires an extended instruction and must cover its required length";

/// The rest of LEN n,
bool BedrockAsmParser::parseLength(Length &Len) {
  Len.Loc = getTok().getLoc();
  int64_t Bytes;
  if (getParser().parseAbsoluteExpression(Bytes))
    return true;
  if (Bytes < 3 || Bytes > BedrockISA::MaxInstructionBytes)
    return Error(Len.Loc, "instruction length must be between 3 and 17");
  Len.Bytes = Bytes;
  return parseToken(AsmToken::Comma, "expected ',' after the length");
}

bool BedrockAsmParser::applyLength(MCInst &Inst, const Length &Len) {
  if (BedrockMC::getRequiredBytes(Inst, MII, getMRI()) > Len.Bytes)
    return Error(Len.Loc, LengthError);
  Inst.setFlags(Inst.getFlags() | Len.Bytes);
  return false;
}

unsigned BedrockAsmParser::validateTargetOperandClass(MCParsedAsmOperand &Op,
                                                      unsigned Class) {
  // A number that the syntax fixes is an immediate here.
  if (Class == MCK_8 && static_cast<BedrockOperand &>(Op).getConstant() == 8)
    return Match_Success;
  return Match_InvalidOperand;
}

bool BedrockAsmParser::matchStatement(SMLoc Loc, OperandVector &Operands,
                                      const Statement &S, MCInst &Inst,
                                      uint64_t &ErrorInfo,
                                      bool MatchingInlineAsm) {
  NeedsExtendedForm = S.Len.has_value();
  switch (MatchInstructionImpl(Operands, Inst, ErrorInfo, MatchingInlineAsm)) {
  case Match_NoExtendedForm:
    return Error(S.Len->Loc, LengthError);
  case Match_Success:
    // The target is the last operand.
    if (!BedrockMC::getRelativeForms(Inst.getOpcode()).empty() &&
        static_cast<BedrockOperand &>(*Operands.back()).getPayloadBytes())
      Inst.setFlags(BedrockII::ExactTarget);
    else
      BedrockMC::takeNarrowestTarget(Inst, MII);
    if (S.Len && applyLength(Inst, *S.Len))
      return true;
    Inst.setLoc(Loc);
    if (Inst.getOpcode() == Bedrock::REPcc_reg &&
        !BedrockMC::isRepeatBody(
            *Inst.getOperand(BedrockMC::RepeatedBody).getInst(),
            Inst.getOperand(BedrockMC::RepeatCond).getImm(), MII))
      return Error(Operands.back()->getStartLoc(),
                   "instruction is not eligible as a repeat body");
    return false;
  case Match_InvalidOperand:
    if (ErrorInfo == ~0ULL || ErrorInfo >= Operands.size())
      return Error(Loc, "invalid operand for instruction");
    if (ErrorInfo >= S.NumMnemonicParts)
      return Error(Operands[ErrorInfo]->getStartLoc(),
                   "invalid operand for instruction");
    // A part of the mnemonic does not go with the others.
    return Error(Loc, "invalid instruction mnemonic");
  default:
    return Error(Loc, "invalid instruction mnemonic");
  }
}

bool BedrockAsmParser::matchAndEmitInstruction(SMLoc IDLoc, unsigned &Opcode,
                                               OperandVector &Operands,
                                               MCStreamer &Out,
                                               uint64_t &ErrorInfo,
                                               bool MatchingInlineAsm) {
  MCInst Inst;
  if (matchStatement(IDLoc, Operands, Current, Inst, ErrorInfo,
                     MatchingInlineAsm))
    return true;
  Opcode = Inst.getOpcode();
  // The streamer does not look for symbols in an instruction in an operand.
  if (Opcode == Bedrock::REPcc_reg)
    for (const MCOperand &Op :
         *Inst.getOperand(BedrockMC::RepeatedBody).getInst())
      if (Op.isExpr())
        Out.visitUsedExpr(*Op.getExpr());
  Out.emitInstruction(Inst, getSTI());
  return false;
}

extern "C" LLVM_ABI LLVM_EXTERNAL_VISIBILITY void
LLVMInitializeBedrockAsmParser() {
  RegisterMCAsmParser<BedrockAsmParser> X(getTheBedrockTarget());
}
