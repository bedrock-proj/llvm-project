//===-- BedrockInstPrinter.cpp - Print Bedrock MCInsts --------------------===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//
//
// Prints instructions in the spelling of the Assembler Source Grammar section
// of the Bedrock reference.
//
//===----------------------------------------------------------------------===//

#include "BedrockInstPrinter.h"
#include "BedrockBaseInfo.h"
#include "BedrockMCTargetDesc.h"
#include "llvm/ADT/APFloat.h"
#include "llvm/MC/MCAsmInfo.h"
#include "llvm/MC/MCExpr.h"
#include "llvm/MC/MCInst.h"
#include "llvm/MC/MCRegister.h"
#include "llvm/Support/MathExtras.h"
#include "llvm/Support/raw_ostream.h"

using namespace llvm;

#define DEBUG_TYPE "asm-printer"

#define PRINT_ALIAS_INSTR
#include "BedrockGenAsmWriter.inc"

void BedrockInstPrinter::printStatement(const MCInst *MI, uint64_t Address,
                                        raw_ostream &O) {
  std::string Text;
  raw_string_ostream Statement(Text);
  if (!printAliasInstr(MI, Address, Statement))
    printInstruction(MI, Address, Statement);
  // The disassembler records an encoded length longer than the required
  // length (Encoding chapter, Assembly Length).
  if (unsigned Length = Bedrock::requestedLength(MI->getFlags()))
    O << "LEN " << Length << ", ";
  O << StringRef(Text).ltrim('\t');
}

void BedrockInstPrinter::printInst(const MCInst *MI, uint64_t Address,
                                   StringRef Annot, const MCSubtargetInfo &STI,
                                   raw_ostream &O) {
  O << '\t';
  printStatement(MI, Address, O);
  printAnnotation(O, Annot);
}

void BedrockInstPrinter::printBody(const MCInst *MI, unsigned OpNo,
                                   raw_ostream &O) {
  O << '(';
  printStatement(MI->getOperand(OpNo).getInst(), 0, O);
  O << ')';
}

void BedrockInstPrinter::printRegName(raw_ostream &OS, MCRegister Reg) {
  OS << getRegisterName(Reg);
}

void BedrockInstPrinter::printOperand(const MCInst *MI, unsigned OpNo,
                                      raw_ostream &O) {
  const MCOperand &Op = MI->getOperand(OpNo);
  if (Op.isReg())
    printRegName(O, Op.getReg());
  else if (Op.isImm())
    O << Op.getImm();
  else
    MAI.printExpr(O, *Op.getExpr());
}

void BedrockInstPrinter::printRelative(const MCInst *MI, uint64_t Address,
                                       unsigned OpNo, raw_ostream &O) {
  const MCOperand &Op = MI->getOperand(OpNo);
  if (Op.isImm())
    O << formatHex(Address + uint64_t(Op.getImm()));
  else
    MAI.printExpr(O, *Op.getExpr());
}

static void printValue(const MCOperand &Op, const MCAsmInfo &MAI,
                       raw_ostream &O) {
  if (Op.isImm())
    O << Op.getImm();
  else
    MAI.printExpr(O, *Op.getExpr());
}

static void printUpdated(StringRef Name, Bedrock::BedrockEAUpdates Update,
                         raw_ostream &O) {
  if (Update == Bedrock::EAPreDecrement)
    O << "--";
  O << Name;
  if (Update == Bedrock::EAPostIncrement)
    O << "++";
}

void BedrockInstPrinter::printEAOperand(const MCInst *MI, unsigned OpNo,
                                        unsigned Kind, raw_ostream &O) {
  using namespace Bedrock;
  ArrayRef<BedrockEAEncoding> Rows = eaEncodings();
  const BedrockEAEncoding &Selector =
      Rows[MI->getOperand(OpNo + EASelector).getImm()];
  int64_t DescriptorRow = MI->getOperand(OpNo + EADescriptor).getImm();
  const MCOperand &Value = MI->getOperand(OpNo + EAValue);

  unsigned Width = eaOperandKind(Kind).Width;
  // An immediate is its value at the width of the operand (Assembler Source
  // Grammar, U-280): the payload, which the decoder extends by its sign, cut
  // to the width. Of the two literals of the value, the signed one is written,
  // so that every encoding of the value writes the same line.
  if (Selector.Kind == EAImmediate) {
    if (Value.isImm() && Width && Width < 64) {
      O << SignExtend64(uint64_t(Value.getImm()), Width);
      return;
    }
    printValue(Value, MAI, O);
    return;
  }
  // A floating-point value is in the format of the operation size, to which a
  // payload of the other format converts (FP extension, FEA Profile). A finite
  // value is a hexadecimal floating constant; any other value is ! and its
  // encoding. A payload of the other format that is a NaN or that the
  // conversion rounds is !, the name of its format and its encoding (Assembler
  // Source Grammar, U-284).
  if (Selector.Kind == EAFloatImmediate) {
    uint64_t Payload = uint64_t(Value.getImm());
    std::optional<uint64_t> Converted =
        Selector.PayloadBits == Width
            ? Payload
            : convertFloat(Payload, Selector.PayloadBits, Width);
    if (!Converted) {
      O << '!' << floatFormatName(Selector.PayloadBits) << formatHex(Payload);
      return;
    }
    uint64_t Bits = *Converted;
    const fltSemantics &Semantics =
        Width == 32 ? APFloat::IEEEsingle() : APFloat::IEEEdouble();
    APInt Encoding(Width, Bits);
    APFloat Float(Semantics, Encoding);
    if (!Float.isFinite()) {
      O << '!' << formatHex(Encoding.getZExtValue());
      return;
    }
    char Text[64];
    Float.convertToHexString(Text, 0, /*UpperCase=*/false,
                             APFloat::rmNearestTiesToEven);
    O << Text;
    return;
  }

  // The address comes from the descriptor of an escape, else the selector.
  const BedrockEAEncoding &Address =
      DescriptorRow >= 0 ? Rows[DescriptorRow] : Selector;
  bool HasBase = Address.BaseBits || Address.FixedBase;
  O << '[';
  if (Address.SegmentBits) {
    printRegName(O, MI->getOperand(OpNo + EASegment).getReg());
    O << ':';
  }
  if (HasBase)
    printUpdated(getRegisterName(MI->getOperand(OpNo + EABase).getReg()),
                 Address.BaseUpdate, O);
  else if (Address.SegmentBits)
    O << '0';
  if (Address.IndexBits) {
    O << " + ";
    printUpdated(getRegisterName(MI->getOperand(OpNo + EAIndex).getReg()),
                 Address.IndexUpdate, O);
    O << " * " << scaleOf(eaOperandKind(Kind));
  }
  if (Selector.PayloadBits) {
    // A payload after a base or segment is a displacement; without them it is
    // the absolute address.
    if (HasBase || Address.SegmentBits || Address.IndexBits)
      O << " + ";
    printValue(Value, MAI, O);
  }
  O << ']';
}
