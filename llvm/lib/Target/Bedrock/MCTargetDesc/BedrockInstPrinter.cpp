//===-- BedrockInstPrinter.cpp - Print a Bedrock MCInst -------------------===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//

#include "MCTargetDesc/BedrockInstPrinter.h"
#include "MCTargetDesc/BedrockBaseInfo.h"
#include "MCTargetDesc/BedrockMCTargetDesc.h"
#include "llvm/MC/MCAsmInfo.h"
#include "llvm/MC/MCExpr.h"
#include "llvm/MC/MCInst.h"
#include "llvm/MC/MCInstrInfo.h"
#include "llvm/MC/MCRegister.h"
#include "llvm/Support/Format.h"
#include "llvm/Support/raw_ostream.h"

using namespace llvm;

#define DEBUG_TYPE "asm-printer"

#include "BedrockGenAsmWriter.inc"

void BedrockInstPrinter::printRegName(raw_ostream &O, MCRegister Reg) {
  O << getRegisterName(Reg);
}

void BedrockInstPrinter::printInst(const MCInst *MI, uint64_t Address,
                                   StringRef Annot, const MCSubtargetInfo &STI,
                                   raw_ostream &O) {
  O << '\t';
  printWithLength(*MI, Address, O);
  printAnnotation(O, Annot);
}

void BedrockInstPrinter::printWithLength(const MCInst &MI, uint64_t Address,
                                         raw_ostream &O) {
  // The flags are the length that LEN gives.
  if (unsigned Length = MI.getFlags() & BedrockII::LengthMask)
    O << "len " << Length << ", ";
  // The text of an instruction starts with a tab.
  std::string Text;
  raw_string_ostream TextStream(Text);
  printInstruction(&MI, Address, TextStream);
  O << StringRef(Text).ltrim();
}

void BedrockInstPrinter::printRepeatBody(const MCInst *MI, unsigned OpNo,
                                         raw_ostream &O) {
  printWithLength(*MI->getOperand(OpNo).getInst(), /*Address=*/0, O);
}

void BedrockInstPrinter::printOperand(const MCInst *MI, unsigned OpNo,
                                      raw_ostream &O) {
  printRegName(O, MI->getOperand(OpNo).getReg());
}

/// ! and the size of a payload.
static void printPayloadSize(unsigned Bytes, raw_ostream &O) {
  O << '!' << "bwlq"[Log2_32(Bytes)];
}

template <unsigned Width>
void BedrockInstPrinter::printImm(const MCInst *MI, unsigned OpNo,
                                  raw_ostream &O) {
  const MCOperand &Op = MI->getOperand(OpNo);
  const unsigned Payload =
      BedrockII::getOperandPayloadBytes(MII.get(MI->getOpcode()), OpNo);
  if (Op.isExpr()) {
    MAI.printExpr(O, *Op.getExpr());
    unsigned Bytes =
        BedrockII::getSpecifierBits(BedrockMC::getSpecifier(Op.getExpr())) / 8;
    if (Payload && Payload != (Bytes ? Bytes : std::min(Width, 32u) / 8))
      printPayloadSize(Payload, O);
    return;
  }
  const int64_t Value = SignExtend64<Width>(Op.getImm());
  O << Value;
  // Say the size if a shorter payload takes the value.
  bool FitsShorter = isIntN(4 * Payload, Value);
  StringRef Name = MII.getName(MI->getOpcode());
  if (Name.starts_with("MOV_simm_") || Name.starts_with("MOVcc_simm_"))
    FitsShorter |= isUIntN(4 * Payload,
                           uint64_t(Value) & maskTrailingOnes<uint64_t>(Width));
  if (Payload > BedrockMC::getLeastPayloadBytes(MI->getOpcode(), MII) &&
      FitsShorter)
    printPayloadSize(Payload, O);
  // MOV_imm8_reg takes the value without a payload.
  else if (Name == "MOV_simm_reg_I8" && Value >= 0)
    printPayloadSize(Payload, O);
}

template <unsigned Width>
void BedrockInstPrinter::printUImm(const MCInst *MI, unsigned OpNo,
                                   raw_ostream &O) {
  const MCOperand &Op = MI->getOperand(OpNo);
  if (Op.isExpr())
    MAI.printExpr(O, *Op.getExpr());
  else {
    const uint64_t Value =
        uint64_t(Op.getImm()) & maskTrailingOnes<uint64_t>(Width);
    O << Value;
    if (Width / 8 > BedrockMC::getLeastPayloadBytes(MI->getOpcode(), MII) &&
        isUIntN(Width / 2, Value))
      printPayloadSize(Width / 8, O);
  }
}

void BedrockInstPrinter::printElementDisplacement(const MCInst *MI,
                                                  unsigned OpNo,
                                                  raw_ostream &O) {
  const MCOperand &Op = MI->getOperand(OpNo);
  if (Op.isExpr() || Op.getImm() >= 0) {
    O << " + ";
    return printImm<64>(MI, OpNo, O);
  }
  const int64_t Value = Op.getImm();
  O << " - " << -static_cast<uint64_t>(Value);
  // Say the size if a shorter payload takes the value.
  const unsigned Payload =
      BedrockII::getOperandPayloadBytes(MII.get(MI->getOpcode()), OpNo);
  if (Payload > 1 && isIntN(4 * Payload, Value))
    printPayloadSize(Payload, O);
}

/// A finite value as a hexadecimal floating constant, and any other as its
/// encoding.
static void printFloat(uint64_t Value, unsigned Bits, raw_ostream &O) {
  APFloat Number(BedrockMC::getFloatFormat(Bits), APInt(Bits, Value));
  if (!Number.isFinite()) {
    O << format_hex(Value, 2 + Bits / 4);
    return;
  }
  char Text[32];
  O << StringRef(Text, Number.convertToHexString(Text, /*HexDigits=*/0,
                                                 /*UpperCase=*/false,
                                                 APFloat::rmNearestTiesToEven));
}

template <unsigned Width>
void BedrockInstPrinter::printFloatImm(const MCInst *MI, unsigned OpNo,
                                       raw_ostream &O) {
  const unsigned Bits =
      8 * BedrockII::getOperandPayloadBytes(MII.get(MI->getOpcode()), OpNo);
  const uint64_t Payload = uint64_t(MI->getOperand(OpNo).getImm()) &
                           maskTrailingOnes<uint64_t>(Bits);
  // Say the format if a shorter payload takes the value. The text is then in
  // that format.
  if (Bits > 16 && BedrockMC::narrowFloat(Payload, Bits, Bits / 2)) {
    printFloat(Payload, Bits, O);
    O << '!' << (Bits == 64 ? 'd' : 's');
    return;
  }
  printFloat(BedrockMC::widenFloat(Payload, Bits, Width), Width, O);
}

void BedrockInstPrinter::printRel(const MCInst *MI, uint64_t Address,
                                  unsigned OpNo, raw_ostream &O) {
  const MCOperand &Op = MI->getOperand(OpNo);
  if (Op.isImm())
    return printImm<64>(MI, OpNo, O);
  MAI.printExpr(O, *Op.getExpr());
  if (MI->getFlags() & BedrockII::ExactTarget)
    printPayloadSize(
        BedrockII::getOperandPayloadBytes(MII.get(MI->getOpcode()), OpNo), O);
}

void BedrockInstPrinter::printAddress(const MCInst *MI, unsigned OpNo,
                                      unsigned Scale, raw_ostream &O) {
  using BedrockISA::EAUpdate;
  MCRegister Segment = MI->getOperand(OpNo + BedrockII::EASegment).getReg();
  MCRegister Base = MI->getOperand(OpNo + BedrockII::EABase).getReg();
  MCRegister Index = MI->getOperand(OpNo + BedrockII::EAIndex).getReg();
  unsigned Mode = MI->getOperand(OpNo + BedrockII::EAMode).getImm();
  const MCOperand &Disp = MI->getOperand(OpNo + BedrockII::EADisplacement);
  EAUpdate Update = BedrockII::getEAUpdate(Mode);

  auto PrintRegister = [&](MCRegister Reg, EAUpdate Increment,
                           EAUpdate Decrement) {
    if (Update == Decrement)
      O << "--";
    printRegName(O, Reg);
    if (Update == Increment)
      O << "++";
  };

  O << '[';
  if (Segment) {
    printRegName(O, Segment);
    O << ':';
  }
  bool HasTerm = true;
  if (Base)
    PrintRegister(Base, EAUpdate::IncrementBase, EAUpdate::DecrementBase);
  else if (Segment)
    O << '0';
  else
    HasTerm = false;
  if (Index) {
    O << " + ";
    PrintRegister(Index, EAUpdate::IncrementIndex, EAUpdate::DecrementIndex);
    O << " * ";
    if (Scale == BedrockII::VBYTES)
      O << "vbytes";
    else if (Scale == BedrockII::PBYTES)
      O << "pbytes";
    else
      O << Scale;
  }

  if (Disp.isExpr()) {
    if (HasTerm)
      O << " + ";
    MAI.printExpr(O, *Disp.getExpr());
    if (BedrockII::isEADisplacementExact(Mode))
      printPayloadSize(BedrockII::getEADisplacementBytes(Mode), O);
  } else {
    int64_t Value = Disp.getImm();
    // Say that a displacement of zero is there, if the EA has a payload for it.
    bool HasPayload = BedrockII::getEADisplacementBytes(Mode) ||
                      (Base == Bedrock::PC && !Index);
    if (!HasTerm)
      O << Value;
    else if (Value < 0)
      O << " - " << -static_cast<uint64_t>(Value);
    else if (Value || HasPayload)
      O << " + " << Value;
    // Say the size if a shorter payload takes the displacement.
    if (BedrockII::isEADisplacementExact(Mode)) {
      MCInst Shortest;
      for (unsigned I = 0; I != BedrockII::NumEAOperands; ++I)
        Shortest.addOperand(MI->getOperand(OpNo + I));
      Shortest.getOperand(BedrockII::EAMode)
          .setImm(BedrockII::makeEAMode(Update, 1));
      unsigned Bytes = BedrockII::getEADisplacementBytes(Mode);
      auto EA = BedrockMC::encodeEA(Shortest, 0, MRI);
      if (EA && EA->DisplacementBytes < Bytes)
        printPayloadSize(Bytes, O);
    }
  }
  O << ']';
}

void BedrockInstPrinter::printCond(const MCInst *MI, unsigned OpNo,
                                   raw_ostream &O) {
  unsigned Cond = MI->getOperand(OpNo).getImm();
  // With the condition T, the names are REP, DJMP and IJMP.
  StringRef Name = MII.getName(MI->getOpcode());
  if (Cond == BedrockMC::COND_T && Name.starts_with("REPcc_"))
    return;
  if (Cond == BedrockMC::COND_T &&
      (Name.starts_with("DJcc_") || Name.starts_with("IJcc_")))
    O << "mp";
  else
    O << BedrockMC::getCondName(Cond);
}

void BedrockInstPrinter::printFloatCond(const MCInst *MI, unsigned OpNo,
                                        raw_ostream &O) {
  O << BedrockMC::getFloatCondName(MI->getOperand(OpNo).getImm());
}

void BedrockInstPrinter::printGPRPair(const MCInst *MI, unsigned OpNo,
                                      raw_ostream &O) {
  O << "pair" << MI->getOperand(OpNo).getImm();
}

void BedrockInstPrinter::printFPRPair(const MCInst *MI, unsigned OpNo,
                                      raw_ostream &O) {
  O << "fpair" << MI->getOperand(OpNo).getImm();
}

void BedrockInstPrinter::printVRPair(const MCInst *MI, unsigned OpNo,
                                     raw_ostream &O) {
  O << "vpair" << MI->getOperand(OpNo).getImm();
}

void BedrockInstPrinter::printPRPair(const MCInst *MI, unsigned OpNo,
                                     raw_ostream &O) {
  O << "ppair" << MI->getOperand(OpNo).getImm();
}

void BedrockInstPrinter::printOrder(const MCInst *MI, unsigned OpNo,
                                    raw_ostream &O) {
  O << BedrockMC::getOrderName(MI->getOperand(OpNo).getImm());
}
