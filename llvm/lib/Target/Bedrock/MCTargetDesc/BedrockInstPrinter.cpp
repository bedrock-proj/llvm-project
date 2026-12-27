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
  printWithLength(*MI, Address, O);
  printAnnotation(O, Annot);
}

void BedrockInstPrinter::printWithLength(const MCInst &MI, uint64_t Address,
                                         raw_ostream &O) {
  printInstruction(&MI, Address, O);
  // The flags are the length that LEN gives, and the operands after those of
  // the instruction are its padding.
  if (unsigned Length = MI.getFlags()) {
    O << " : LEN " << Length;
    for (unsigned I = MII.get(MI.getOpcode()).getNumOperands();
         I != MI.getNumOperands(); ++I) {
      uint64_t Byte = MI.getOperand(I).getImm();
      O << ", ";
      if (Byte == 0)
        O << "ILLEGAL";
      else if (Byte == 1)
        O << "NOP";
      else
        O << format_hex(Byte, 4);
    }
  }
}

void BedrockInstPrinter::printRepeatBody(const MCInst *MI, unsigned OpNo,
                                         raw_ostream &O) {
  // The text of an instruction starts with a tab.
  std::string Body;
  raw_string_ostream BodyStream(Body);
  printWithLength(*MI->getOperand(OpNo).getInst(), /*Address=*/0, BodyStream);
  O << '(' << StringRef(Body).ltrim() << ')';
}

void BedrockInstPrinter::printOperand(const MCInst *MI, unsigned OpNo,
                                      raw_ostream &O) {
  printRegName(O, MI->getOperand(OpNo).getReg());
}

template <unsigned Width>
void BedrockInstPrinter::printImm(const MCInst *MI, unsigned OpNo,
                                  raw_ostream &O) {
  const MCOperand &Op = MI->getOperand(OpNo);
  if (Op.isExpr())
    MAI.printExpr(O, *Op.getExpr());
  else
    O << SignExtend64<Width>(Op.getImm());
}

template <unsigned Width>
void BedrockInstPrinter::printUImm(const MCInst *MI, unsigned OpNo,
                                   raw_ostream &O) {
  const MCOperand &Op = MI->getOperand(OpNo);
  if (Op.isExpr())
    MAI.printExpr(O, *Op.getExpr());
  else
    O << (uint64_t(Op.getImm()) & maskTrailingOnes<uint64_t>(Width));
}

void BedrockInstPrinter::printRel(const MCInst *MI, uint64_t Address,
                                  unsigned OpNo, raw_ostream &O) {
  printImm<64>(MI, OpNo, O);
}

void BedrockInstPrinter::printEA(const MCInst *MI, unsigned OpNo,
                                 raw_ostream &O) {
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
  }

  if (Disp.isExpr()) {
    if (HasTerm)
      O << " + ";
    MAI.printExpr(O, *Disp.getExpr());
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
  }
  O << ']';
}

void BedrockInstPrinter::printCond(const MCInst *MI, unsigned OpNo,
                                   raw_ostream &O) {
  unsigned Cond = MI->getOperand(OpNo).getImm();
  // The condition T has no name in REP.
  if (MI->getOpcode() != Bedrock::REPcc_reg || Cond != BedrockMC::COND_T)
    O << BedrockMC::getCondName(Cond);
}

void BedrockInstPrinter::printOrder(const MCInst *MI, unsigned OpNo,
                                    raw_ostream &O) {
  O << BedrockMC::getOrderName(MI->getOperand(OpNo).getImm());
}
