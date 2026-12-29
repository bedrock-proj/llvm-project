//===-- BedrockZeroExtension.cpp - Remove zero extensions -----------------===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//
//
// An instruction that writes a register at a size zero-extends its result to
// the register. A caller zero-extends the unsigned arguments that are shorter
// than a register, and a callee such a result. This pass removes a MOV.B, MOV.W
// or MOV.L that extends a value that has no bits above that size.
//
//===----------------------------------------------------------------------===//

#include "Bedrock.h"
#include "BedrockInstrInfo.h"
#include "BedrockMachineFunctionInfo.h"
#include "MCTargetDesc/BedrockBaseInfo.h"
#include "llvm/ADT/SmallPtrSet.h"
#include "llvm/CodeGen/MachineFunctionPass.h"
#include "llvm/CodeGen/MachineRegisterInfo.h"
#include "llvm/CodeGen/TargetRegisterInfo.h"
#include "llvm/CodeGen/TargetSubtargetInfo.h"
#include "llvm/IR/Function.h"
#include "llvm/InitializePasses.h"
#include "llvm/Support/MathExtras.h"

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

/// The size in bits that a callee zero-extends the result in Copy from, or 64.
static unsigned getCallResultBits(const MachineInstr &Copy,
                                  const TargetRegisterInfo *TRI) {
  MCRegister Result = Copy.getOperand(1).getReg().asMCReg();
  for (const MachineInstr &MI :
       make_range(std::next(Copy.getReverseIterator()),
                  Copy.getParent()->instr_rend())) {
    if (!MI.isCall()) {
      if (MI.modifiesRegister(Result, TRI))
        return 64;
      continue;
    }
    if (Result != Bedrock::R0 || !MI.getOperand(0).isGlobal())
      return 64;
    const auto *Callee = dyn_cast<Function>(MI.getOperand(0).getGlobal());
    if (!Callee || !Callee->getReturnType()->isIntegerTy() ||
        !Callee->hasRetAttribute(Attribute::ZExt))
      return 64;
    return Callee->getReturnType()->getIntegerBitWidth();
  }
  return 64;
}

namespace {
/// Finds if the value of a register is less than 2 to the power of Bits.
class ValueRange {
  const MachineRegisterInfo &MRI;
  const TargetRegisterInfo *TRI;
  const BedrockMachineFunctionInfo &Info;
  const unsigned Bits;
  using Set = SmallPtrSet<const MachineInstr *, 8>;

  bool fits(const MachineOperand &MO, Set &Visited, unsigned Depth) const;
  bool fits(Register Reg, Set &Visited, unsigned Depth) const;

public:
  ValueRange(const MachineFunction &MF, unsigned Bits)
      : MRI(MF.getRegInfo()), TRI(MF.getSubtarget().getRegisterInfo()),
        Info(*MF.getInfo<BedrockMachineFunctionInfo>()), Bits(Bits) {}

  bool contains(Register Reg) const {
    Set Visited;
    return fits(Reg, Visited, 0);
  }
};
} // end anonymous namespace

bool ValueRange::fits(const MachineOperand &MO, Set &Visited,
                      unsigned Depth) const {
  if (MO.isImm())
    return isUIntN(Bits, MO.getImm());
  return MO.isReg() && fits(MO.getReg(), Visited, Depth);
}

/// A register in Visited is assumed to fit, which holds for each step of a loop
/// when everything that reaches the loop fits.
bool ValueRange::fits(Register Reg, Set &Visited, unsigned Depth) const {
  constexpr unsigned MaxDepth = 8;
  if (!Reg.isVirtual() || Depth > MaxDepth)
    return false;
  auto Argument = Info.ZeroExtendedArguments.find(Reg);
  if (Argument != Info.ZeroExtendedArguments.end() && Argument->second <= Bits)
    return true;
  const MachineInstr *Def = MRI.getVRegDef(Reg);
  if (!Def)
    return false;
  if (BedrockII::getResultBits(Def->getDesc()) <= Bits)
    return true;
  if (!Visited.insert(Def).second)
    return true;

  auto Fits = [&](unsigned OpNo) {
    return fits(Def->getOperand(OpNo), Visited, Depth + 1);
  };
  // What the attempt with one operand assumes is no use to the other.
  auto EitherFits = [&](unsigned First, unsigned Second) {
    Set Saved = Visited;
    if (Fits(First))
      return true;
    Visited = std::move(Saved);
    return Fits(Second);
  };

  if (Def->isPHI()) {
    for (unsigned I = 1; I < Def->getNumOperands(); I += 2)
      if (!Fits(I))
        return false;
    return true;
  }
  if (Def->isFullCopy()) {
    if (Def->getOperand(1).getReg().isPhysical())
      return getCallResultBits(*Def, TRI) <= Bits;
    return Fits(1);
  }

#define SIZES(FORM)                                                            \
  case Bedrock::FORM##_L:                                                      \
  case Bedrock::FORM##_Q:
#define IMMEDIATES(FORM)                                                       \
  case Bedrock::FORM##_L_I8:                                                   \
  case Bedrock::FORM##_L_I16:                                                  \
  case Bedrock::FORM##_L_I32:                                                  \
  case Bedrock::FORM##_Q_I8:                                                   \
  case Bedrock::FORM##_Q_I16:                                                  \
  case Bedrock::FORM##_Q_I32:
  switch (Def->getOpcode()) {
  default:
    return false;
  // These write a constant, one bit or a count of bits.
  case Bedrock::CLR_reg_q:
  case Bedrock::SETcc_reg:
    return true;
  case Bedrock::MOV_imm8_reg:
    return Fits(1);
    SIZES(CLZ_reg_reg)
    SIZES(CTZ_reg_reg)
    SIZES(POPCNT_reg_reg)
    return Bits >= 7;
  case Bedrock::FMOV_reg_general_S:
    return Bits >= 32;
  // The result is not greater than the operand.
  case Bedrock::MOV_reg_reg_L:
  case Bedrock::MOV_reg_reg_bw_B:
  case Bedrock::MOV_reg_reg_bw_W:
    return Fits(1);
    SIZES(AND_ea_reg)
    return Fits(Def->getNumExplicitOperands() - 1);
    SIZES(SHR_imm_reg)
    SIZES(SHR_reg_reg)
    SIZES(BIC_reg_reg)
    SIZES(DIVU_reg_reg)
    IMMEDIATES(DIVU_imm_reg)
    return Fits(2);
    SIZES(AND_reg_reg)
    IMMEDIATES(AND_imm_reg)
    SIZES(MODU_reg_reg)
    IMMEDIATES(MODU_imm_reg)
    SIZES(MINU_reg_reg)
    IMMEDIATES(MINU_imm_reg)
    return EitherFits(1, 2);
    SIZES(OR_reg_reg)
    IMMEDIATES(OR_imm_reg)
    SIZES(XOR_reg_reg)
    IMMEDIATES(XOR_imm_reg)
    SIZES(MAXU_reg_reg)
    IMMEDIATES(MAXU_imm_reg)
    return Fits(1) && Fits(2);
    // A condition that is false leaves the register as it is.
    SIZES(MOVcc_reg_reg)
    return Fits(2) && Fits(3);
  }
#undef IMMEDIATES
#undef SIZES
}

/// The size of the zero extension that MI does, or 0.
static unsigned getExtensionBits(const MachineInstr &MI) {
  switch (MI.getOpcode()) {
  default:
    return 0;
  case Bedrock::MOV_reg_reg_bw_B:
    return 8;
  case Bedrock::MOV_reg_reg_bw_W:
    return 16;
  case Bedrock::MOV_reg_reg_L:
    return 32;
  }
}

bool BedrockZeroExtension::runOnMachineFunction(MachineFunction &MF) {
  if (skipFunction(MF.getFunction()))
    return false;
  MachineRegisterInfo &MRI = MF.getRegInfo();
  bool Changed = false;
  for (MachineBasicBlock &MBB : MF) {
    for (MachineInstr &MI : make_early_inc_range(MBB)) {
      unsigned Bits = getExtensionBits(MI);
      if (!Bits)
        continue;
      Register To = MI.getOperand(0).getReg();
      Register From = MI.getOperand(1).getReg();
      if (!To.isVirtual() || !ValueRange(MF, Bits).contains(From) ||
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
