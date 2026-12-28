//===-- BedrockZeroExtension.cpp - Remove zero extensions -----------------===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//
//
// An instruction that writes a register at a size zero-extends its result to
// the register. This pass removes a MOV.L that extends such a result again.
//
//===----------------------------------------------------------------------===//

#include "Bedrock.h"
#include "BedrockInstrInfo.h"
#include "llvm/ADT/SmallPtrSet.h"
#include "llvm/ADT/SmallVector.h"
#include "llvm/CodeGen/MachineFunctionPass.h"
#include "llvm/CodeGen/MachineRegisterInfo.h"
#include "llvm/InitializePasses.h"

using namespace llvm;

#define DEBUG_TYPE "bedrock-zero-extension"
#define PASS_NAME "Bedrock zero extension removal"

namespace {

class BedrockZeroExtension : public MachineFunctionPass {
public:
  static char ID;
  BedrockZeroExtension() : MachineFunctionPass(ID) {}

  bool runOnMachineFunction(MachineFunction &MF) override;
  StringRef getPassName() const override { return PASS_NAME; }
  MachineFunctionProperties getRequiredProperties() const override {
    return MachineFunctionProperties().setIsSSA();
  }
  void getAnalysisUsage(AnalysisUsage &AU) const override {
    AU.setPreservesCFG();
    MachineFunctionPass::getAnalysisUsage(AU);
  }
};

} // end anonymous namespace

char BedrockZeroExtension::ID = 0;

INITIALIZE_PASS(BedrockZeroExtension, DEBUG_TYPE, PASS_NAME, false, false)

FunctionPass *llvm::createBedrockZeroExtensionPass() {
  return new BedrockZeroExtension();
}

/// Whether bits 63 to 32 of the register that MI writes are zero.
static bool writesZeroExtended(const MachineInstr &MI) {
  switch (MI.getOpcode()) {
  default:
    return false;
#define BINARY(NAME)                                                           \
  case Bedrock::NAME##_reg_reg_L:                                              \
  case Bedrock::NAME##_ea_reg_L:                                               \
  case Bedrock::NAME##_imm_reg_L_I8:                                           \
  case Bedrock::NAME##_imm_reg_L_I16:                                          \
  case Bedrock::NAME##_imm_reg_L_I32:
    BINARY(ADD)
    BINARY(SUB)
    BINARY(AND)
    BINARY(OR)
    BINARY(XOR)
    BINARY(MUL)
    BINARY(DIVS)
    BINARY(DIVU)
    BINARY(MODS)
    BINARY(MODU)
    BINARY(MAXS)
    BINARY(MAXU)
    BINARY(MINS)
    BINARY(MINU)
#undef BINARY
  case Bedrock::SHL_reg_reg_L:
  case Bedrock::SHR_reg_reg_L:
  case Bedrock::SAR_reg_reg_L:
  case Bedrock::SHL_imm_reg_L:
  case Bedrock::SHR_imm_reg_L:
  case Bedrock::SAR_imm_reg_L:
  case Bedrock::ROL_imm_reg_L:
  case Bedrock::ROR_imm_reg_L:
  case Bedrock::INC_reg_L:
  case Bedrock::DEC_reg_L:
  case Bedrock::NEG_reg_L:
  case Bedrock::NOT_reg_L:
  case Bedrock::LEA_ea_reg_L:
  case Bedrock::BFEXTU_regs_L:
  case Bedrock::MOV_ea_reg_B:
  case Bedrock::MOV_ea_reg_W:
  case Bedrock::MOV_ea_reg_L:
  case Bedrock::MOV_reg_reg_bw_B:
  case Bedrock::MOV_reg_reg_bw_W:
  case Bedrock::MOV_reg_reg_L:
  case Bedrock::FMOV_reg_general_S:
  case Bedrock::MOV_imm8_reg:
  case Bedrock::CLR_reg_q:
  case Bedrock::SETcc_reg:
    return true;
  }
}

static bool isZeroExtended(Register Reg, const MachineRegisterInfo &MRI) {
  SmallVector<Register> Worklist = {Reg};
  SmallPtrSet<const MachineInstr *, 8> Visited;
  while (!Worklist.empty()) {
    Register R = Worklist.pop_back_val();
    if (!R.isVirtual())
      return false;
    const MachineInstr *Def = MRI.getVRegDef(R);
    if (!Def)
      return false;
    if (!Visited.insert(Def).second)
      continue;
    if (Def->isPHI()) {
      for (unsigned I = 1; I < Def->getNumOperands(); I += 2)
        Worklist.push_back(Def->getOperand(I).getReg());
    } else if (Def->isFullCopy()) {
      Worklist.push_back(Def->getOperand(1).getReg());
    } else if (!writesZeroExtended(*Def)) {
      return false;
    }
  }
  return true;
}

bool BedrockZeroExtension::runOnMachineFunction(MachineFunction &MF) {
  if (skipFunction(MF.getFunction()))
    return false;
  MachineRegisterInfo &MRI = MF.getRegInfo();
  bool Changed = false;
  for (MachineBasicBlock &MBB : MF) {
    for (MachineInstr &MI : make_early_inc_range(MBB)) {
      if (MI.getOpcode() != Bedrock::MOV_reg_reg_L)
        continue;
      Register To = MI.getOperand(0).getReg();
      Register From = MI.getOperand(1).getReg();
      if (!To.isVirtual() || !isZeroExtended(From, MRI) ||
          !MRI.constrainRegClass(From, MRI.getRegClass(To)))
        continue;
      MRI.replaceRegWith(To, From);
      MRI.clearKillFlags(From);
      MI.eraseFromParent();
      Changed = true;
    }
  }
  return Changed;
}
