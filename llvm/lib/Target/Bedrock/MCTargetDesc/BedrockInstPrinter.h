//===-- BedrockInstPrinter.h - Print a Bedrock MCInst -----------*- C++ -*-===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//

#ifndef LLVM_LIB_TARGET_BEDROCK_MCTARGETDESC_BEDROCKINSTPRINTER_H
#define LLVM_LIB_TARGET_BEDROCK_MCTARGETDESC_BEDROCKINSTPRINTER_H

#include "llvm/MC/MCInstPrinter.h"

namespace llvm {

class BedrockInstPrinter : public MCInstPrinter {
public:
  BedrockInstPrinter(const MCAsmInfo &MAI, const MCInstrInfo &MII,
                     const MCRegisterInfo &MRI)
      : MCInstPrinter(MAI, MII, MRI) {}

  void printInst(const MCInst *MI, uint64_t Address, StringRef Annot,
                 const MCSubtargetInfo &STI, raw_ostream &O) override;
  void printRegName(raw_ostream &O, MCRegister Reg) override;

  std::pair<const char *, uint64_t>
  getMnemonic(const MCInst &MI) const override;
  void printInstruction(const MCInst *MI, uint64_t Address, raw_ostream &O);
  void printWithLength(const MCInst &MI, uint64_t Address, raw_ostream &O);
  static const char *getRegisterName(MCRegister Reg);

  /// Inline assembly has EAs without an instruction.
  void printAddress(const MCInst *MI, unsigned OpNo, unsigned Scale,
                    raw_ostream &O);

private:
  void printOperand(const MCInst *MI, unsigned OpNo, raw_ostream &O);
  /// The address of an access whose size is the scale.
  template <unsigned Scale>
  void printEA(const MCInst *MI, unsigned OpNo, raw_ostream &O) {
    printAddress(MI, OpNo, Scale, O);
  }
  /// An immediate of an operation on Width bits.
  template <unsigned Width>
  void printImm(const MCInst *MI, unsigned OpNo, raw_ostream &O);
  template <unsigned Width>
  void printUImm(const MCInst *MI, unsigned OpNo, raw_ostream &O);
  void printElementDisplacement(const MCInst *MI, unsigned OpNo,
                                raw_ostream &O);
  /// A floating-point immediate of an operation on values of Width bits.
  template <unsigned Width>
  void printFloatImm(const MCInst *MI, unsigned OpNo, raw_ostream &O);
  void printRel(const MCInst *MI, uint64_t Address, unsigned OpNo,
                raw_ostream &O);
  void printCond(const MCInst *MI, unsigned OpNo, raw_ostream &O);
  void printFloatCond(const MCInst *MI, unsigned OpNo, raw_ostream &O);
  void printRepeatBody(const MCInst *MI, unsigned OpNo, raw_ostream &O);
  void printGPRPair(const MCInst *MI, unsigned OpNo, raw_ostream &O);
  void printFPRPair(const MCInst *MI, unsigned OpNo, raw_ostream &O);
  void printVRPair(const MCInst *MI, unsigned OpNo, raw_ostream &O);
  void printPRPair(const MCInst *MI, unsigned OpNo, raw_ostream &O);
  void printOrder(const MCInst *MI, unsigned OpNo, raw_ostream &O);
};

} // namespace llvm

#endif // LLVM_LIB_TARGET_BEDROCK_MCTARGETDESC_BEDROCKINSTPRINTER_H
