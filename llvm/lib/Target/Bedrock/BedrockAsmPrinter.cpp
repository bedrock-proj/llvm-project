//===-- BedrockAsmPrinter.cpp - Bedrock assembly printer ------------------===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//

#include "Bedrock.h"
#include "BedrockTargetMachine.h"
#include "MCTargetDesc/BedrockInstPrinter.h"
#include "TargetInfo/BedrockTargetInfo.h"
#include "llvm/CodeGen/AsmPrinter.h"
#include "llvm/CodeGen/MachineInstr.h"
#include "llvm/MC/MCAsmInfo.h"
#include "llvm/MC/MCContext.h"
#include "llvm/MC/MCExpr.h"
#include "llvm/MC/MCInstBuilder.h"
#include "llvm/MC/MCStreamer.h"
#include "llvm/MC/TargetRegistry.h"
#include "llvm/Support/Compiler.h"

using namespace llvm;

#define DEBUG_TYPE "bedrock-asm-printer"

namespace {

class BedrockAsmPrinter : public AsmPrinter {
public:
  static char ID;

  BedrockAsmPrinter(TargetMachine &TM, std::unique_ptr<MCStreamer> Streamer)
      : AsmPrinter(TM, std::move(Streamer), ID) {}

  StringRef getPassName() const override { return "Bedrock Assembly Printer"; }

  void emitInstruction(const MachineInstr *MI) override;
  bool PrintAsmOperand(const MachineInstr *MI, unsigned OpNo,
                       const char *ExtraCode, raw_ostream &OS) override;
  bool PrintAsmMemoryOperand(const MachineInstr *MI, unsigned OpNo,
                             const char *ExtraCode, raw_ostream &OS) override;

private:
  MCSymbol *getOperandSymbol(const MachineOperand &MO);
  MCOperand lowerOperand(const MachineOperand &MO);
  void emitTLSDescCall(const MachineInstr &MI);
  void emitRepeatedMove(const MachineInstr &MI);
};

} // end anonymous namespace

char BedrockAsmPrinter::ID = 0;

INITIALIZE_PASS(BedrockAsmPrinter, "bedrock-asm-printer",
                "Bedrock Assembly Printer", false, false)

extern "C" LLVM_ABI LLVM_EXTERNAL_VISIBILITY void
LLVMInitializeBedrockAsmPrinter() {
  RegisterAsmPrinter<BedrockAsmPrinter> X(getTheBedrockTarget());
}

MCSymbol *BedrockAsmPrinter::getOperandSymbol(const MachineOperand &MO) {
  switch (MO.getType()) {
  case MachineOperand::MO_MachineBasicBlock:
    return MO.getMBB()->getSymbol();
  case MachineOperand::MO_GlobalAddress:
    return getSymbolPreferLocal(*MO.getGlobal());
  case MachineOperand::MO_ExternalSymbol:
    return GetExternalSymbolSymbol(MO.getSymbolName());
  case MachineOperand::MO_BlockAddress:
    return GetBlockAddressSymbol(MO.getBlockAddress());
  case MachineOperand::MO_ConstantPoolIndex:
    return GetCPISymbol(MO.getIndex());
  case MachineOperand::MO_JumpTableIndex:
    return GetJTISymbol(MO.getIndex());
  default:
    llvm_unreachable("this operand has no symbol");
  }
}

MCOperand BedrockAsmPrinter::lowerOperand(const MachineOperand &MO) {
  if (MO.isReg())
    return MCOperand::createReg(MO.getReg());
  if (MO.isImm())
    return MCOperand::createImm(MO.getImm());
  const MCExpr *Expr = MCSymbolRefExpr::create(
      getOperandSymbol(MO), MO.getTargetFlags(), OutContext);
  if (!MO.isMBB() && !MO.isJTI() && MO.getOffset())
    Expr = MCBinaryExpr::createAdd(
        Expr, MCConstantExpr::create(MO.getOffset(), OutContext), OutContext);
  return MCOperand::createExpr(Expr);
}

/// The descriptor and the call are what the linker can replace.
void BedrockAsmPrinter::emitTLSDescCall(const MachineInstr &MI) {
  const MachineOperand &Symbol = MI.getOperand(0);
  EmitToStreamer(*OutStreamer,
                 MCInstBuilder(Bedrock::LEA_ea_reg_Q)
                     .addReg(Bedrock::R0)
                     .addReg(MCRegister())
                     .addReg(Bedrock::PC)
                     .addReg(MCRegister())
                     .addImm(BedrockII::makeEAMode(BedrockISA::EAUpdate::None))
                     .addOperand(lowerOperand(Symbol)));
  MCSymbol *Call = OutContext.createTempSymbol();
  OutStreamer->emitLabel(Call);
  OutStreamer->emitRelocDirective(
      *MCSymbolRefExpr::create(Call, OutContext), "R_BEDROCK_TLSDESC_CALL",
      MCSymbolRefExpr::create(getOperandSymbol(Symbol), OutContext), SMLoc());
  EmitToStreamer(*OutStreamer,
                 MCInstBuilder(Bedrock::CALL_ea)
                     .addReg(MCRegister())
                     .addReg(Bedrock::R0)
                     .addReg(MCRegister())
                     .addImm(BedrockII::makeEAMode(BedrockISA::EAUpdate::None))
                     .addImm(0));
}

/// The register of a selector operand.
static MCRegister getSegmentRegister(const MachineOperand &MO) {
  uint64_t Selector = MO.getImm();
  if (Selector >= Bedrock::SREGRegClass.getNumRegs())
    report_fatal_error("no segment register has this selector");
  return Bedrock::SREGRegClass.getRegister(Selector);
}

/// REP of a move of bytes that increments its addresses.
void BedrockAsmPrinter::emitRepeatedMove(const MachineInstr &MI) {
  auto GetIncremented = [](const MachineOperand &Address) {
    return std::array{
        MCOperand::createReg(MCRegister()),
        MCOperand::createReg(Address.getReg()),
        MCOperand::createReg(MCRegister()),
        MCOperand::createImm(
            BedrockII::makeEAMode(BedrockISA::EAUpdate::IncrementBase)),
        MCOperand::createImm(0)};
  };
  MCInst *Move = OutContext.createMCInst();
  switch (MI.getOpcode()) {
  case Bedrock::REP_COPY:
    Move->setOpcode(Bedrock::MOV_ea_ea_B);
    for (const MCOperand &Op : GetIncremented(MI.getOperand(2)))
      Move->addOperand(Op);
    break;
  case Bedrock::REP_FILL:
    Move->setOpcode(Bedrock::MOV_reg_ea_B);
    Move->addOperand(lowerOperand(MI.getOperand(4)));
    break;
  case Bedrock::REP_CLEAR:
    Move->setOpcode(Bedrock::CLR_ea_B);
    break;
  }
  for (const MCOperand &Op : GetIncremented(MI.getOperand(1)))
    Move->addOperand(Op);
  EmitToStreamer(*OutStreamer, MCInstBuilder(Bedrock::REPcc_reg)
                                   .addImm(BedrockMC::COND_T)
                                   .addReg(MI.getOperand(0).getReg())
                                   .addInst(Move));
}

void BedrockAsmPrinter::emitInstruction(const MachineInstr *MI) {
  Bedrock_MC::verifyInstructionPredicates(MI->getOpcode(),
                                          getSubtargetInfo().getFeatureBits());
  MCInst Inst;
  Inst.setOpcode(MI->getOpcode());
  for (const MachineOperand &MO : MI->operands())
    if (!MO.isRegMask() && !(MO.isReg() && MO.isImplicit()))
      Inst.addOperand(lowerOperand(MO));

  switch (MI->getOpcode()) {
  case Bedrock::TLSDESC_CALL:
    emitTLSDescCall(*MI);
    return;
  case Bedrock::REP_COPY:
  case Bedrock::REP_FILL:
  case Bedrock::REP_CLEAR:
    emitRepeatedMove(*MI);
    return;
  case Bedrock::RESTORE_PAIR:
    Inst.setOpcode(Bedrock::POPP_pair);
    break;
  case Bedrock::RESTORE_FPAIR:
    Inst.setOpcode(Bedrock::FPOPP_pair);
    break;
  case Bedrock::RESTORE_VPAIR:
    Inst.setOpcode(Bedrock::VPOPP_pair);
    break;
  case Bedrock::RESTORE_PPAIR:
    Inst.setOpcode(Bedrock::PPOPP_pair);
    break;
  case Bedrock::TAIL_rel:
    Inst.setOpcode(Bedrock::JMP_rel_I16);
    break;
  case Bedrock::TAIL_reg:
    Inst.setOpcode(Bedrock::JMP_reg_Q);
    break;
  case Bedrock::RDSEG_selector:
    Inst.setOpcode(Bedrock::RDSEG_sreg);
    Inst.getOperand(1) =
        MCOperand::createReg(getSegmentRegister(MI->getOperand(1)));
    break;
  case Bedrock::WRSEG_selector:
    Inst.setOpcode(Bedrock::WRSEG_reg);
    Inst.getOperand(0) =
        MCOperand::createReg(getSegmentRegister(MI->getOperand(0)));
    break;
  }

  BedrockMC::takeNarrowestTarget(
      Inst, *MF->getSubtarget().getInstrInfo());
  EmitToStreamer(*OutStreamer, Inst);
}

bool BedrockAsmPrinter::PrintAsmOperand(const MachineInstr *MI, unsigned OpNo,
                                        const char *ExtraCode,
                                        raw_ostream &OS) {
  // The generic code knows modifiers such as 'c' and 'n'.
  if (!AsmPrinter::PrintAsmOperand(MI, OpNo, ExtraCode, OS))
    return false;
  if (ExtraCode && ExtraCode[0])
    return true;
  MCOperand Op = lowerOperand(MI->getOperand(OpNo));
  if (Op.isReg())
    OS << BedrockInstPrinter::getRegisterName(Op.getReg());
  else if (Op.isImm())
    OS << Op.getImm();
  else
    MAI->printExpr(OS, *Op.getExpr());
  return false;
}

bool BedrockAsmPrinter::PrintAsmMemoryOperand(const MachineInstr *MI,
                                              unsigned OpNo,
                                              const char *ExtraCode,
                                              raw_ostream &OS) {
  if (ExtraCode && ExtraCode[0])
    return true;
  MCInst EA;
  for (unsigned I = 0; I != BedrockII::NumEAOperands; ++I)
    EA.addOperand(lowerOperand(MI->getOperand(OpNo + I)));
  BedrockInstPrinter(*MAI, *MF->getSubtarget().getInstrInfo(),
                     *MF->getSubtarget().getRegisterInfo())
      .printAddress(&EA, 0, /*Scale=*/1, OS);
  return false;
}
