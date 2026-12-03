//===-- BedrockAsmParser.cpp - Parse Bedrock assembly ---------------------===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//
//
// Parses the instruction statements of the Assembler Source Grammar section of
// the Bedrock reference and encodes each with the shortest encoding that its
// operands allow (Encoding chapter, Assembly Length).
//
//===----------------------------------------------------------------------===//

#include "MCTargetDesc/BedrockBaseInfo.h"
#include "MCTargetDesc/BedrockMCTargetDesc.h"
#include "TargetInfo/BedrockTargetInfo.h"
#include "llvm/ADT/APFloat.h"
#include "llvm/ADT/StringExtras.h"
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
#include "llvm/Support/Compiler.h"
#include "llvm/Support/MathExtras.h"

using namespace llvm;

#define DEBUG_TYPE "bedrock-asm-parser"

namespace {

// Whether an N-bit field holds Value, read at Width bits (U-280). The value is
// a Width-bit value, signed or unsigned; the field gives it with sign or zero
// extension. A Width of 0 is the integer that the bits give.
bool fitsField(int64_t Value, unsigned Bits, bool Signed, unsigned Width) {
  if (Width == 0)
    return Signed ? isIntN(Bits, Value) : isUIntN(Bits, Value);
  if (!isIntN(Width, Value) && !isUIntN(Width, Value))
    return false;
  uint64_t Target = uint64_t(Value) & maskTrailingOnes<uint64_t>(Width);
  uint64_t Low = uint64_t(Value) & maskTrailingOnes<uint64_t>(Bits);
  uint64_t Extended = Signed ? uint64_t(SignExtend64(Low, Bits)) : Low;
  return (Extended & maskTrailingOnes<uint64_t>(Width)) == Target;
}

// The address width of a displacement and an absolute address.
constexpr unsigned AddressBits = 64;

struct Address {
  MCRegister Segment;
  MCRegister Base;
  bool ZeroBase = false;
  Bedrock::BedrockEAUpdates BaseUpdate = Bedrock::EANoUpdate;
  MCRegister Index;
  Bedrock::BedrockEAUpdates IndexUpdate = Bedrock::EANoUpdate;
  std::optional<int64_t> Scale;
  // A scale that names a register group whose width the implementation gives.
  StringRef ScaleName;
  const MCExpr *Displacement = nullptr;
};

// The encoding that an EA operand takes: the rows of its selector and of its
// descriptor, and its bytes after the opcode space.
struct EAChoice {
  unsigned Selector;
  int64_t Descriptor;
  unsigned Bytes;
};

// A floating-point value (Assembler Source Grammar, Expressions and Literals):
// a C floating constant, which the operand's format rounds to nearest, ties to
// even, or ! and the encoding; with Format, the encoding is of the format of
// Format bits, which the payload has (U-284).
struct FloatLiteral {
  std::string Text;
  bool Negative = false;
  std::optional<uint64_t> Encoding;
  std::optional<unsigned> Format;

  // The encoding in the format of Bits bits, or none when the format cannot
  // hold it.
  std::optional<uint64_t> in(unsigned Bits) const {
    if (Encoding)
      return isUIntN(Bits, *Encoding) ? Encoding : std::nullopt;
    const fltSemantics *Semantics = Bits == 32   ? &APFloat::IEEEsingle()
                                    : Bits == 64 ? &APFloat::IEEEdouble()
                                                 : nullptr;
    if (!Semantics)
      return std::nullopt;
    APFloat Value(*Semantics);
    if (!Value.convertFromString(Text, APFloat::rmNearestTiesToEven))
      return std::nullopt;
    if (Negative)
      Value.changeSign();
    return Value.bitcastToAPInt().getZExtValue();
  }
};

class BedrockOperand : public MCParsedAsmOperand {
  enum KindTy { Token, Register, Immediate, Memory, Body, Float } Kind;
  FloatLiteral FloatValue;
  SMLoc Start, End;
  StringRef Tok;
  // The encoded length that a LEN prefix of the mnemonic's statement requests.
  unsigned Length = 0;
  MCRegister Reg;
  const MCExpr *Imm = nullptr;
  Address Mem;
  const MCRegisterInfo *MRI = nullptr;
  const MCInst *Inst = nullptr;

public:
  BedrockOperand(KindTy Kind, SMLoc Start, SMLoc End)
      : Kind(Kind), Start(Start), End(End) {}

  static std::unique_ptr<BedrockOperand> createToken(StringRef Tok, SMLoc S,
                                                     unsigned Length = 0) {
    auto Op = std::make_unique<BedrockOperand>(Token, S, S);
    Op->Tok = Tok;
    Op->Length = Length;
    return Op;
  }
  static std::unique_ptr<BedrockOperand> createBody(const MCInst *Inst, SMLoc S,
                                                    SMLoc E) {
    auto Op = std::make_unique<BedrockOperand>(Body, S, E);
    Op->Inst = Inst;
    return Op;
  }
  static std::unique_ptr<BedrockOperand> createFloat(const FloatLiteral &Value,
                                                     SMLoc S, SMLoc E) {
    auto Op = std::make_unique<BedrockOperand>(Float, S, E);
    Op->FloatValue = Value;
    return Op;
  }
  unsigned getLength() const { return Length; }
  bool isBody() const { return Kind == Body; }
  const MCInst *getBody() const { return Inst; }
  void addBodyOperands(MCInst &MI, unsigned N) const {
    MI.addOperand(MCOperand::createInst(Inst));
  }
  static std::unique_ptr<BedrockOperand> createReg(MCRegister Reg, SMLoc S,
                                                   SMLoc E) {
    auto Op = std::make_unique<BedrockOperand>(Register, S, E);
    Op->Reg = Reg;
    return Op;
  }
  static std::unique_ptr<BedrockOperand> createImm(const MCExpr *Imm, SMLoc S,
                                                   SMLoc E) {
    auto Op = std::make_unique<BedrockOperand>(Immediate, S, E);
    Op->Imm = Imm;
    return Op;
  }
  static std::unique_ptr<BedrockOperand>
  createMem(const Address &Mem, const MCRegisterInfo *MRI, SMLoc S, SMLoc E) {
    auto Op = std::make_unique<BedrockOperand>(Memory, S, E);
    Op->Mem = Mem;
    Op->MRI = MRI;
    return Op;
  }

  bool isToken() const override { return Kind == Token; }
  bool isImm() const override { return Kind == Immediate; }
  bool isReg() const override { return Kind == Register; }
  bool isMem() const override { return Kind == Memory; }
  StringRef getToken() const { return Tok; }
  MCRegister getReg() const override { return Reg; }
  SMLoc getStartLoc() const override { return Start; }
  SMLoc getEndLoc() const override { return End; }

  void print(raw_ostream &OS, const MCAsmInfo &) const override {
    OS << "<bedrock operand " << unsigned(Kind) << ">";
  }

  std::optional<int64_t> constant() const {
    int64_t Value;
    if (Kind == Immediate && Imm->evaluateAsAbsolute(Value))
      return Value;
    return std::nullopt;
  }

  template <int64_t Value> bool isFixedImmediate() const {
    return constant() == Value;
  }

  template <unsigned Bits, bool Signed, unsigned Width, unsigned Allowed>
  bool isImmediate() const {
    if (Kind != Immediate)
      return false;
    std::optional<int64_t> Value = constant();
    // An expression without a value at assembly is a fixup, which cannot meet
    // a set of allowed values.
    if (!Value)
      return Allowed == 0;
    return fitsField(*Value, Bits, Signed, Width) &&
           Bedrock::allows(Allowed,
                           uint64_t(*Value) & maskTrailingOnes<uint64_t>(Bits));
  }

  // A target address, which the code emitter makes a displacement.
  bool isRelative() const { return Kind == Immediate; }

  std::optional<EAChoice> chooseEA(unsigned KindIndex) const;

  template <unsigned KindIndex> bool isEA() const {
    return chooseEA(KindIndex).has_value();
  }

  void addRegOperands(MCInst &Inst, unsigned N) const {
    Inst.addOperand(MCOperand::createReg(Reg));
  }

  void addImmOperands(MCInst &Inst, unsigned N) const {
    if (std::optional<int64_t> Value = constant())
      Inst.addOperand(MCOperand::createImm(*Value));
    else
      Inst.addOperand(MCOperand::createExpr(Imm));
  }

  template <unsigned KindIndex>
  void addEAOperands(MCInst &Inst, unsigned N) const {
    std::optional<EAChoice> Choice = chooseEA(KindIndex);
    assert(Choice && "the matcher took an EA that no encoding holds");
    auto Reg = [&](MCRegister R) {
      Inst.addOperand(MCOperand::createReg(Kind == Memory ? R : MCRegister()));
    };
    Inst.addOperand(MCOperand::createImm(Choice->Selector));
    Inst.addOperand(MCOperand::createImm(Choice->Descriptor));
    Reg(Mem.Segment);
    Reg(Mem.Base);
    Reg(Mem.Index);
    if (Kind == Float) {
      const Bedrock::BedrockEAEncoding &Row =
          Bedrock::eaEncodings()[Choice->Selector];
      Inst.addOperand(MCOperand::createImm(*floatPayload(
          Row.PayloadBits, Bedrock::eaOperandKind(KindIndex).Width)));
      return;
    }
    const MCExpr *Value = Kind == Memory ? Mem.Displacement : Imm;
    int64_t Constant = 0;
    if (!Value || Value->evaluateAsAbsolute(Constant))
      Inst.addOperand(MCOperand::createImm(Constant));
    else
      Inst.addOperand(MCOperand::createExpr(Value));
  }

private:
  // The payload of PayloadBits bits that gives the value in the operation
  // format of Width bits: the encoding itself, or one of a narrower format
  // that converts to it (FP extension, FEA Profile).
  std::optional<uint64_t> floatPayload(unsigned PayloadBits,
                                       unsigned Width) const {
    // A named format is the format of the payload.
    if (FloatValue.Format)
      return *FloatValue.Format == PayloadBits ? FloatValue.in(PayloadBits)
                                               : std::nullopt;
    std::optional<uint64_t> Value = FloatValue.in(Width);
    if (!Value || PayloadBits == Width)
      return Value;
    if (PayloadBits > Width)
      return std::nullopt;
    return Bedrock::convertFloat(*Value, Width, PayloadBits);
  }
  bool inClass(MCRegister R, unsigned Class) const {
    return R && MRI->getRegClass(Class).contains(R);
  }
  bool takesValue(const Bedrock::BedrockEAEncoding &Row, bool Signed,
                  unsigned Width, const MCExpr *Value) const;
  bool matchesAddress(const Bedrock::BedrockEAEncoding &Row,
                      const Bedrock::BedrockEAOperandKind &Kind) const;
};

bool BedrockOperand::takesValue(const Bedrock::BedrockEAEncoding &Row,
                                bool Signed, unsigned Width,
                                const MCExpr *Value) const {
  int64_t Constant = 0;
  if (Row.PayloadBits == 0)
    return !Value || (Value->evaluateAsAbsolute(Constant) && Constant == 0);
  if (!Value)
    return true;
  // An expression without a value at assembly is a fixup of the widest
  // payload.
  if (!Value->evaluateAsAbsolute(Constant))
    return Row.PayloadBits == 64;
  return fitsField(Constant, Row.PayloadBits, Signed, Width);
}

bool BedrockOperand::matchesAddress(
    const Bedrock::BedrockEAEncoding &Row,
    const Bedrock::BedrockEAOperandKind &Kind) const {
  using namespace Bedrock;
  if (Row.SegmentBits ? !inClass(Mem.Segment, Row.SegmentClass)
                      : bool(Mem.Segment))
    return false;
  if (Row.BaseBits) {
    if (!inClass(Mem.Base, Row.BaseClass) || Mem.BaseUpdate != Row.BaseUpdate)
      return false;
  } else if (Row.FixedBase) {
    if (Mem.Base != MCRegister(Row.FixedBase) || Mem.BaseUpdate != EANoUpdate)
      return false;
  } else if (Mem.Base || Mem.BaseUpdate != EANoUpdate ||
             Mem.ZeroBase != bool(Row.SegmentBits)) {
    // A segment without a base writes 0 in its place.
    return false;
  }
  // The scale is the interpretation width in bytes, or the name of the
  // register group whose width the implementation gives (U-285).
  bool Scaled =
      Kind.Width
          ? Mem.Scale == Kind.Width / 8 && Mem.ScaleName.empty()
          : !Mem.Scale &&
                Mem.ScaleName.equals_insensitive(Bedrock::scaleOf(Kind));
  if (Row.IndexBits)
    return inClass(Mem.Index, Row.IndexClass) &&
           Mem.IndexUpdate == Row.IndexUpdate && Scaled;
  return !Mem.Index && !Mem.Scale && Mem.ScaleName.empty();
}

std::optional<EAChoice> BedrockOperand::chooseEA(unsigned KindIndex) const {
  using namespace Bedrock;
  if (Kind != Memory && Kind != Immediate && Kind != Float)
    return std::nullopt;
  const BedrockEAOperandKind &OperandKind = eaOperandKind(KindIndex);
  ArrayRef<BedrockEAEncoding> Rows = eaEncodings();
  std::optional<EAChoice> Best;
  auto Consider = [&](unsigned Selector, int64_t Descriptor) {
    const BedrockEAEncoding &Row = Rows[Selector];
    unsigned Bytes = Row.DescriptorBytes + Row.PayloadBits / 8;
    if (!Best || Bytes < Best->Bytes)
      Best = EAChoice{Selector, Descriptor, Bytes};
  };
  for (unsigned Selector = 0; Selector != Rows.size(); ++Selector) {
    const BedrockEAEncoding &Row = Rows[Selector];
    if (Row.Kind == EAExtended || !takesEncoding(OperandKind, Row))
      continue;
    if (Kind == Immediate) {
      if (Row.Kind == EAImmediate &&
          takesValue(Row, Row.PayloadSigned, OperandKind.Width, Imm))
        Consider(Selector, -1);
      continue;
    }
    // A floating-point value is in the format of the operation size; a
    // payload of a narrower format takes it when it converts to the value.
    if (Kind == Float) {
      if (Row.Kind == EAFloatImmediate &&
          floatPayload(Row.PayloadBits, OperandKind.Width))
        Consider(Selector, -1);
      continue;
    }
    // A payload after a base, a segment or an index is a displacement;
    // without them it is the absolute address.
    if (Row.Kind == EAMemory && matchesAddress(Row, OperandKind) &&
        takesValue(Row, Row.PayloadSigned, AddressBits, Mem.Displacement))
      Consider(Selector, -1);
    if (Row.Kind != EAEscape ||
        !takesValue(Row, Row.PayloadSigned, AddressBits, Mem.Displacement))
      continue;
    for (unsigned Descriptor = 0; Descriptor != Rows.size(); ++Descriptor) {
      const BedrockEAEncoding &Extended = Rows[Descriptor];
      if (Extended.Kind == EAExtended &&
          Extended.Bits == 8 * Row.DescriptorBytes &&
          takesEncoding(OperandKind, Extended) &&
          matchesAddress(Extended, OperandKind))
        Consider(Selector, Descriptor);
    }
  }
  return Best;
}

class BedrockAsmParser : public MCTargetAsmParser {
  const MCRegisterInfo *MRI;
  // The relation that ruled out the encodings of the statement that
  // findShortest last found none for, if one did.
  const Bedrock::BedrockOperandRelation *Broken = nullptr;

#define GET_ASSEMBLER_HEADER
#include "BedrockGenAsmMatcher.inc"

  bool parseRegister(MCRegister &Reg, SMLoc &StartLoc, SMLoc &EndLoc) override;
  ParseStatus tryParseRegister(MCRegister &Reg, SMLoc &StartLoc,
                               SMLoc &EndLoc) override;
  bool parseInstruction(ParseInstructionInfo &Info, StringRef Name,
                        SMLoc NameLoc, OperandVector &Operands) override;
  bool matchAndEmitInstruction(SMLoc IDLoc, unsigned &Opcode,
                               OperandVector &Operands, MCStreamer &Out,
                               uint64_t &ErrorInfo,
                               bool MatchingInlineAsm) override;
  unsigned validateTargetOperandClass(MCParsedAsmOperand &Op,
                                      unsigned Kind) override {
    return Match_InvalidOperand;
  }

  MCRegister matchRegister(StringRef Name) const;
  bool parseStatement(StringRef Name, SMLoc NameLoc, OperandVector &Operands,
                      AsmToken::TokenKind End);
  bool parseOperand(OperandVector &Operands, bool BracketTokens);
  bool parseAddress(OperandVector &Operands);
  bool parseBracketTokens(OperandVector &Operands);
  bool writesBrackets(StringRef Mnemonic) const;
  bool parseBody(OperandVector &Operands);
  bool parseUpdatedRegister(MCRegister &Reg,
                            Bedrock::BedrockEAUpdates &Update);
  bool findShortest(OperandVector &Operands, MCInst &Inst);
  bool reportNoMatch(OperandVector &Operands, SMLoc Loc, uint64_t &ErrorInfo,
                     bool MatchingInlineAsm);

public:
  BedrockAsmParser(const MCSubtargetInfo &STI, MCAsmParser &Parser,
                   const MCInstrInfo &MII)
      : MCTargetAsmParser(STI, MII),
        MRI(Parser.getContext().getRegisterInfo()) {
    setAvailableFeatures(ComputeAvailableFeatures(STI.getFeatureBits()));
  }

  enum BedrockMatchResultTy : unsigned {
    Match_Dummy = FIRST_TARGET_MATCH_RESULT_TY,
#define GET_OPERAND_DIAGNOSTIC_TYPES
#include "BedrockGenAsmMatcher.inc"
#undef GET_OPERAND_DIAGNOSTIC_TYPES
  };
};

} // end anonymous namespace

#define GET_REGISTER_MATCHER
#define GET_SUBTARGET_FEATURE_NAME
#define GET_MATCHER_IMPLEMENTATION
#include "BedrockGenAsmMatcher.inc"

// Register names do not depend on case (Assembler Source Grammar, Names).
MCRegister BedrockAsmParser::matchRegister(StringRef Name) const {
  return MatchRegisterName(Name.upper());
}

bool BedrockAsmParser::parseRegister(MCRegister &Reg, SMLoc &StartLoc,
                                     SMLoc &EndLoc) {
  if (!tryParseRegister(Reg, StartLoc, EndLoc).isSuccess())
    return Error(StartLoc, "expected a register");
  return false;
}

ParseStatus BedrockAsmParser::tryParseRegister(MCRegister &Reg,
                                               SMLoc &StartLoc,
                                               SMLoc &EndLoc) {
  const AsmToken &Tok = getTok();
  StartLoc = Tok.getLoc();
  if (Tok.isNot(AsmToken::Identifier))
    return ParseStatus::NoMatch;
  Reg = matchRegister(Tok.getIdentifier());
  if (!Reg)
    return ParseStatus::NoMatch;
  EndLoc = Tok.getEndLoc();
  Lex();
  return ParseStatus::Success;
}

// A register with an optional -- before it or ++ after it.
bool BedrockAsmParser::parseUpdatedRegister(
    MCRegister &Reg, Bedrock::BedrockEAUpdates &Update) {
  auto &Lexer = getLexer();
  Update = Bedrock::EANoUpdate;
  if (Lexer.is(AsmToken::Minus) && Lexer.peekTok().is(AsmToken::Minus)) {
    Lex();
    Lex();
    Update = Bedrock::EAPreDecrement;
  }
  SMLoc S, E;
  if (!tryParseRegister(Reg, S, E).isSuccess())
    return true;
  if (Update == Bedrock::EANoUpdate && Lexer.is(AsmToken::Plus) &&
      Lexer.peekTok().is(AsmToken::Plus)) {
    Lex();
    Lex();
    Update = Bedrock::EAPostIncrement;
  }
  return false;
}

// [segment: base + index * scale + displacement], each part optional, or
// [absolute address].
bool BedrockAsmParser::parseAddress(OperandVector &Operands) {
  auto &Lexer = getLexer();
  SMLoc S = getTok().getLoc();
  Lex(); // [
  Address Mem;
  if (Lexer.is(AsmToken::Identifier) &&
      matchRegister(getTok().getIdentifier()) &&
      Lexer.peekTok().is(AsmToken::Colon)) {
    Mem.Segment = matchRegister(getTok().getIdentifier());
    Lex();
    Lex();
  }
  bool First = true;
  while (true) {
    bool IsRegister =
        (Lexer.is(AsmToken::Identifier) &&
         matchRegister(getTok().getIdentifier())) ||
        (Lexer.is(AsmToken::Minus) && Lexer.peekTok().is(AsmToken::Minus));
    if (IsRegister) {
      MCRegister Reg;
      Bedrock::BedrockEAUpdates Update;
      SMLoc RegLoc = getTok().getLoc();
      if (parseUpdatedRegister(Reg, Update))
        return Error(RegLoc, "expected a register");
      if (First) {
        Mem.Base = Reg;
        Mem.BaseUpdate = Update;
      } else if (!Mem.Index) {
        Mem.Index = Reg;
        Mem.IndexUpdate = Update;
        if (Lexer.is(AsmToken::Star)) {
          Lex();
          // The scale is an integer literal, or the name of a register group
          // (Assembler Source Grammar).
          if (Lexer.is(AsmToken::Integer))
            Mem.Scale = getTok().getIntVal();
          else if (Lexer.is(AsmToken::Identifier))
            Mem.ScaleName = getTok().getIdentifier();
          else
            return Error(getTok().getLoc(), "expected the scale");
          Lex();
        }
      } else {
        return Error(RegLoc, "an address has at most a base and an index");
      }
    } else if (First && Mem.Segment && Lexer.is(AsmToken::Integer) &&
               getTok().getIntVal() == 0 &&
               Lexer.peekTok().isNot(AsmToken::Star)) {
      // A segment without a base writes 0 in its place.
      Lex();
      Mem.ZeroBase = true;
    } else {
      const MCExpr *Displacement;
      SMLoc DispLoc = getTok().getLoc();
      if (getParser().parseExpression(Displacement))
        return Error(DispLoc, "expected a displacement");
      Mem.Displacement = Displacement;
      if (Lexer.isNot(AsmToken::RBrac))
        return Error(getTok().getLoc(), "expected ']' after the displacement");
    }
    First = false;
    if (Lexer.is(AsmToken::RBrac))
      break;
    if (Lexer.isNot(AsmToken::Plus))
      return Error(getTok().getLoc(), "expected '+' or ']'");
    Lex();
  }
  SMLoc E = getTok().getEndLoc();
  Lex(); // ]
  Operands.push_back(BedrockOperand::createMem(Mem, MRI, S, E));
  return false;
}

// Whether a syntax line of the mnemonic writes brackets as text around other
// operands (the address of VGATHER and VSCATTER) rather than as an EA.
bool BedrockAsmParser::writesBrackets(StringRef Mnemonic) const {
  auto Range = std::equal_range(std::begin(MatchTable0), std::end(MatchTable0),
                                Mnemonic, LessOpcode());
  for (const MatchEntry *It = Range.first; It != Range.second; ++It)
    for (uint8_t Class : It->Classes)
      if (Class == MCK__91_)
        return true;
  return false;
}

// Brackets written as text: each bracket, sign and scale is a token, and each
// register and expression is an operand.
bool BedrockAsmParser::parseBracketTokens(OperandVector &Operands) {
  auto &Lexer = getLexer();
  auto Token = [&] {
    Operands.push_back(
        BedrockOperand::createToken(getTok().getString(), getTok().getLoc()));
    Lex();
  };
  Token(); // [
  while (Lexer.isNot(AsmToken::RBrac)) {
    if (Lexer.is(AsmToken::Plus)) {
      Token();
      continue;
    }
    if (Lexer.is(AsmToken::Star)) {
      Token();
      if (Lexer.isNot(AsmToken::Integer))
        return Error(getTok().getLoc(), "expected the scale");
      Token();
      continue;
    }
    MCRegister Reg;
    SMLoc RegStart, RegEnd;
    if (tryParseRegister(Reg, RegStart, RegEnd).isSuccess()) {
      Operands.push_back(BedrockOperand::createReg(Reg, RegStart, RegEnd));
      continue;
    }
    const MCExpr *Expr;
    SMLoc S = getTok().getLoc(), E;
    if (getParser().parseExpression(Expr, E))
      return Error(S, "expected a register or a displacement");
    Operands.push_back(BedrockOperand::createImm(Expr, S, E));
  }
  Token(); // ]
  return false;
}

// An integer literal (Assembler Source Grammar, Expressions and Literals): 0x
// and hexadecimal digits, 0b and binary digits, or decimal digits that do not
// start with 0 unless they are 0. Returns true when Text is not one.
static bool parseIntegerLiteral(StringRef Text, uint64_t &Value) {
  unsigned Radix = 10;
  if (Text.starts_with_insensitive("0x"))
    Radix = 16;
  else if (Text.starts_with_insensitive("0b"))
    Radix = 2;
  else if (Text.size() > 1 && Text[0] == '0')
    return true;
  if (Radix != 10)
    Text = Text.drop_front(2);
  return Text.empty() || Text.getAsInteger(Radix, Value);
}

bool BedrockAsmParser::parseOperand(OperandVector &Operands,
                                    bool BracketTokens) {
  SMLoc S = getTok().getLoc();
  if (getLexer().is(AsmToken::LBrac))
    return BracketTokens ? parseBracketTokens(Operands)
                         : parseAddress(Operands);
  if (getLexer().is(AsmToken::LParen))
    return parseBody(Operands);
  // A floating-point value: an optional sign and a floating constant, or !
  // and an integer literal, or !, the size suffix name of a format and an
  // integer literal, which the lexer gives as one identifier (U-284).
  auto &Lexer = getLexer();
  if (Lexer.is(AsmToken::Exclaim) && Lexer.peekTok().is(AsmToken::Identifier)) {
    Lex();
    StringRef Text = getTok().getIdentifier();
    FloatLiteral Value;
    Value.Format = Bedrock::floatFormatBits(Text[0]);
    uint64_t Encoding;
    if (!Value.Format || parseIntegerLiteral(Text.drop_front(), Encoding))
      return Error(getTok().getLoc(), "expected the name of a format and an "
                                      "integer literal after '!'");
    Value.Encoding = Encoding;
    SMLoc E = getTok().getEndLoc();
    Lex();
    Operands.push_back(BedrockOperand::createFloat(Value, S, E));
    return false;
  }
  if (Lexer.is(AsmToken::Exclaim) && Lexer.peekTok().is(AsmToken::Integer)) {
    Lex();
    FloatLiteral Value;
    Value.Encoding = getTok().getAPIntVal().getLimitedValue();
    SMLoc E = getTok().getEndLoc();
    Lex();
    Operands.push_back(BedrockOperand::createFloat(Value, S, E));
    return false;
  }
  if (Lexer.is(AsmToken::Real) ||
      ((Lexer.is(AsmToken::Minus) || Lexer.is(AsmToken::Plus)) &&
       Lexer.peekTok().is(AsmToken::Real))) {
    FloatLiteral Value;
    if (!Lexer.is(AsmToken::Real)) {
      Value.Negative = Lexer.is(AsmToken::Minus);
      Lex();
    }
    Value.Text = getTok().getString().str();
    SMLoc E = getTok().getEndLoc();
    Lex();
    Operands.push_back(BedrockOperand::createFloat(Value, S, E));
    return false;
  }
  MCRegister Reg;
  SMLoc RegStart, RegEnd;
  if (tryParseRegister(Reg, RegStart, RegEnd).isSuccess()) {
    Operands.push_back(BedrockOperand::createReg(Reg, RegStart, RegEnd));
    return false;
  }
  const MCExpr *Expr;
  SMLoc E;
  if (getParser().parseExpression(Expr, E))
    return Error(S, "expected an operand");
  Operands.push_back(BedrockOperand::createImm(Expr, S, E));
  return false;
}

// The body of a repeat: an instruction statement in parentheses.
bool BedrockAsmParser::parseBody(OperandVector &Operands) {
  SMLoc S = getTok().getLoc();
  Lex(); // (
  StringRef Name;
  SMLoc NameLoc = getTok().getLoc();
  if (getParser().parseIdentifier(Name))
    return Error(NameLoc, "expected an instruction statement");
  SmallVector<std::unique_ptr<MCParsedAsmOperand>, 8> Statement;
  if (parseStatement(Name, NameLoc, Statement, AsmToken::RParen))
    return true;
  SMLoc E = getTok().getEndLoc();
  Lex(); // )
  MCInst Inst;
  if (!findShortest(Statement, Inst)) {
    uint64_t ErrorInfo;
    return reportNoMatch(Statement, NameLoc, ErrorInfo, false);
  }
  MCInst *Body = getContext().createMCInst();
  *Body = Inst;
  Operands.push_back(BedrockOperand::createBody(Body, S, E));
  return false;
}

bool BedrockAsmParser::parseInstruction(ParseInstructionInfo &Info,
                                        StringRef Name, SMLoc NameLoc,
                                        OperandVector &Operands) {
  if (parseStatement(Name, NameLoc, Operands, AsmToken::EndOfStatement))
    return true;
  Lex();
  return false;
}

// An instruction statement up to the End token: a length prefix, the mnemonic
// and the operands.
bool BedrockAsmParser::parseStatement(StringRef Name, SMLoc NameLoc,
                                      OperandVector &Operands,
                                      AsmToken::TokenKind End) {
  unsigned RequestedLength = 0;
  // A length prefix: LEN, an integer literal and a comma, then the mnemonic.
  if (Name.equals_insensitive("LEN")) {
    int64_t Length;
    SMLoc LengthLoc = getTok().getLoc();
    if (getParser().parseAbsoluteExpression(Length))
      return Error(LengthLoc, "expected an encoded length");
    // n is an encoded length that the length field can give.
    const Bedrock::BedrockLengthField &Field = Bedrock::lengthField();
    int64_t L = Length - Field.Base;
    if (L < 0 || L > int64_t(maskTrailingOnes<unsigned>(Field.Bits)) ||
        L == Field.Invalid)
      return Error(LengthLoc, "no value of the length field gives the length");
    if (parseToken(AsmToken::Comma, "expected ',' after the length"))
      return true;
    NameLoc = getTok().getLoc();
    if (getParser().parseIdentifier(Name))
      return Error(NameLoc, "expected a mnemonic after the length");
    RequestedLength = Length;
  }
  // A /name suffix follows the other suffixes (CMPXCHG.Q/ACQUIRE). A mnemonic
  // with its suffixes has no space, so it is one run of source characters. The
  // common parser passes a lowercase copy as Name; NameLoc is in the source.
  while (getLexer().is(AsmToken::Slash)) {
    const char *Start = NameLoc.getPointer();
    const char *Slash = getTok().getLoc().getPointer();
    if (Slash != Start + Name.size())
      return Error(getTok().getLoc(),
                   "a mnemonic with its suffixes does not contain a space");
    Lex();
    AsmToken Suffix = getTok();
    if (Suffix.isNot(AsmToken::Identifier) ||
        Suffix.getLoc().getPointer() != Slash + 1)
      return Error(Suffix.getLoc(), "expected a name right after '/'");
    Lex();
    Name = StringRef(Start, Suffix.getString().end() - Start);
  }
  // Another spelling of a mnemonic (JZ for JEQ, REP for REPT) is the mnemonic.
  std::string Lower = Name.lower();
  StringRef Spelling = Lower;
  applyMnemonicAliases(Spelling, getAvailableFeatures(), 0);
  if (Spelling != Lower)
    Name = Spelling;
  Operands.push_back(
      BedrockOperand::createToken(Name, NameLoc, RequestedLength));
  if (getLexer().is(End))
    return false;
  bool BracketTokens = writesBrackets(StringRef(Name).lower());
  if (parseOperand(Operands, BracketTokens))
    return true;
  while (getLexer().is(AsmToken::Comma)) {
    Lex();
    if (parseOperand(Operands, BracketTokens))
      return true;
  }
  if (getLexer().isNot(End))
    return Error(getTok().getLoc(), "unexpected token in the operand list");
  return false;
}

// Of the encodings whose operand classes take the operands and whose operands
// keep the relations of the instruction (Restrictions), the one with the
// shortest required length; with a LEN prefix, of the encodings with a length
// field that the requested length holds (Encoding chapter, Assembly Length).
bool BedrockAsmParser::findShortest(OperandVector &Operands, MCInst &Inst) {
  auto &MnemonicOp = static_cast<BedrockOperand &>(*Operands[0]);
  StringRef Mnemonic = MnemonicOp.getToken();
  unsigned RequestedLength = MnemonicOp.getLength();
  std::string Lower = Mnemonic.lower();
  auto Range = std::equal_range(std::begin(MatchTable0), std::end(MatchTable0),
                                StringRef(Lower), LessOpcode());
  const FeatureBitset &Available = getAvailableFeatures();
  std::optional<unsigned> BestLength;
  Broken = nullptr;
  for (const MatchEntry *It = Range.first; It != Range.second; ++It) {
    const FeatureBitset &Required = FeatureBitsets[It->RequiredFeaturesIdx];
    if ((Available & Required) != Required)
      continue;
    unsigned Actual = 1;
    bool Valid = true;
    for (uint8_t Class : It->Classes) {
      auto Formal = static_cast<MatchClassKind>(Class);
      if (Formal == InvalidMatchClass)
        break;
      if (Actual >= Operands.size() ||
          validateOperandClass(*Operands[Actual], Formal, getSTI()) !=
              Match_Success) {
        Valid = false;
        break;
      }
      ++Actual;
    }
    if (!Valid || Actual != Operands.size())
      continue;
    MCInst Candidate;
    convertToMCInst(It->ConvertFn, Candidate, It->Opcode, Operands);
    const MCInstrDesc &Desc = MII.get(It->Opcode);
    unsigned Length = Bedrock::requiredLength(Candidate, Desc);
    // Only an extended form has the length field that a request sets.
    if (RequestedLength && (!Bedrock::hasLengthField(Desc.TSFlags) ||
                            Length > RequestedLength))
      continue;
    // A body that the Repeat field of the instruction does not allow.
    if (std::optional<unsigned> Body = Bedrock::bodyOperand(Desc))
      if (!Bedrock::takesBody(
              Desc.TSFlags,
              MII.get(Candidate.getOperand(*Body).getInst()->getOpcode())
                  .TSFlags))
        continue;
    if (const Bedrock::BedrockOperandRelation *Relation =
            Bedrock::brokenRelation(Candidate, *MRI)) {
      Broken = Relation;
      continue;
    }
    if (!BestLength || Length < *BestLength) {
      BestLength = Length;
      Inst = Candidate;
    }
  }
  if (BestLength && RequestedLength)
    Inst.setFlags(RequestedLength);
  if (BestLength)
    Broken = nullptr;
  return BestLength.has_value();
}

bool BedrockAsmParser::matchAndEmitInstruction(SMLoc IDLoc, unsigned &Opcode,
                                               OperandVector &Operands,
                                               MCStreamer &Out,
                                               uint64_t &ErrorInfo,
                                               bool MatchingInlineAsm) {
  MCInst Inst;
  if (findShortest(Operands, Inst)) {
    Inst.setLoc(IDLoc);
    Out.emitInstruction(Inst, getSTI());
    Opcode = Inst.getOpcode();
    return false;
  }
  return reportNoMatch(Operands, IDLoc, ErrorInfo, MatchingInlineAsm);
}

// No encoding takes the statement: a relation of its operands, or else the
// reason that the generated matcher gives, unless its operands match and the
// length request or the body rules it out.
bool BedrockAsmParser::reportNoMatch(OperandVector &Operands, SMLoc IDLoc,
                                     uint64_t &ErrorInfo,
                                     bool MatchingInlineAsm) {
  if (Broken) {
    if (Broken->Sum)
      return Error(IDLoc, "the two immediates add to " +
                              Twine(unsigned(Broken->Limit)) +
                              " or more, the bits of the operation size");
    return Error(IDLoc, "two operands that must differ name the same "
                        "register");
  }
  MCInst Inst;
  FeatureBitset MissingFeatures;
  unsigned Result = MatchInstructionImpl(Operands, Inst, ErrorInfo,
                                         MissingFeatures, MatchingInlineAsm);
  unsigned RequestedLength =
      static_cast<BedrockOperand &>(*Operands[0]).getLength();
  switch (Result) {
  case Match_MissingFeature: {
    std::string Message = "the instruction requires:";
    for (unsigned I = 0, E = MissingFeatures.size(); I != E; ++I)
      if (MissingFeatures[I])
        Message += std::string(" ") + getSubtargetFeatureName(I);
    return Error(IDLoc, Message);
  }
  case Match_MnemonicFail:
    return Error(IDLoc, "unknown mnemonic");
  case Match_InvalidOperand:
  case Match_Immediate:
  case Match_EA: {
    SMLoc Loc = IDLoc;
    if (ErrorInfo != ~0ULL && ErrorInfo < Operands.size())
      Loc = Operands[ErrorInfo]->getStartLoc();
    if (Result == Match_Immediate)
      return Error(Loc, "the value does not fit the immediate");
    if (Result == Match_EA)
      return Error(Loc, "no EA form of the operand encodes this address");
    return Error(Loc, "invalid operand for the instruction");
  }
  default:
    if (RequestedLength)
      return Error(IDLoc, "no extended form encodes the operands in the "
                          "requested length");
    for (const auto &Op : Operands)
      if (static_cast<BedrockOperand &>(*Op).isBody())
        return Error(Op->getStartLoc(),
                     "the Repeat field of the body does not allow it here");
    return Error(IDLoc, "invalid instruction");
  }
}

extern "C" LLVM_ABI LLVM_EXTERNAL_VISIBILITY void
LLVMInitializeBedrockAsmParser() {
  RegisterMCAsmParser<BedrockAsmParser> X(getTheBedrockTarget());
}
