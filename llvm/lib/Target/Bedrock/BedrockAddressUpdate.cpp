//===-- BedrockAddressUpdate.cpp - Let accesses step their addresses ------===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//
//
// An EA can increment its base or its index after it uses it, or decrement it
// before. This pass runs after register allocation. It finds an instruction
// that steps a register, and an access near it whose EA can do the same.
//
//===----------------------------------------------------------------------===//

#include "Bedrock.h"
#include "BedrockInstrInfo.h"
#include "BedrockSubtarget.h"
#include "llvm/CodeGen/MachineFunctionPass.h"
#include "llvm/InitializePasses.h"

using namespace llvm;

#define DEBUG_TYPE "bedrock-address-update"
#define PASS_NAME "Bedrock address update"

namespace {

/// Reg += Amount, and nothing else.
struct Step {
  Register Reg;
  int64_t Amount;
  /// If Amount counts vectors, and not bytes.
  bool IsVectors = false;
};

class BedrockAddressUpdate : public MachineFunctionPass {
public:
  static char ID;
  BedrockAddressUpdate() : MachineFunctionPass(ID) {}

  bool runOnMachineFunction(MachineFunction &MF) override;
  StringRef getPassName() const override { return PASS_NAME; }
  MachineFunctionProperties getRequiredProperties() const override {
    return MachineFunctionProperties().setNoVRegs();
  }
  void getAnalysisUsage(AnalysisUsage &AU) const override {
    AU.setPreservesCFG();
    MachineFunctionPass::getAnalysisUsage(AU);
  }

private:
  const TargetRegisterInfo *TRI = nullptr;

  MachineInstr *findAccess(MachineInstr &Update, Register Reg, bool Forward);
  bool moveInto(MachineInstr &Access, const Step &S, bool AccessIsAfter);
};

} // end anonymous namespace

char BedrockAddressUpdate::ID = 0;

INITIALIZE_PASS(BedrockAddressUpdate, DEBUG_TYPE, PASS_NAME, false, false)

FunctionPass *llvm::createBedrockAddressUpdatePass() {
  return new BedrockAddressUpdate();
}

static std::optional<Step> getStep(const MachineInstr &MI) {
  // The elements of a vector for each 128 bits.
  auto GetVectors = [&](int64_t Elements) -> std::optional<Step> {
    int64_t Amount = MI.getOperand(1).getImm();
    if (Amount % Elements != 0)
      return std::nullopt;
    return Step{MI.getOperand(0).getReg(), Amount / Elements,
                /*IsVectors=*/true};
  };
  switch (MI.getOpcode()) {
  default:
    return std::nullopt;
  // Each adds a multiple of the elements that a vector has at its size.
  case Bedrock::VECADD_imm_reg_B:
    return GetVectors(1);
  case Bedrock::VECADD_imm_reg_W:
    return GetVectors(2);
  case Bedrock::VECADD_imm_reg_L:
    return GetVectors(4);
  case Bedrock::VECADD_imm_reg_Q:
    return GetVectors(8);
  case Bedrock::INC_reg_Q:
    return Step{MI.getOperand(0).getReg(), 1};
  case Bedrock::DEC_reg_Q:
    return Step{MI.getOperand(0).getReg(), -1};
  case Bedrock::LEA_ea_reg_Q: {
    Register Reg = MI.getOperand(0).getReg();
    const MachineOperand &Disp = MI.getOperand(1 + BedrockII::EADisplacement);
    if (MI.getOperand(1 + BedrockII::EABase).getReg() != Reg ||
        MI.getOperand(1 + BedrockII::EAIndex).getReg() || !Disp.isImm() ||
        BedrockII::getEAUpdate(MI.getOperand(1 + BedrockII::EAMode).getImm()) !=
            BedrockISA::EAUpdate::None)
      return std::nullopt;
    return Step{Reg, Disp.getImm()};
  }
  }
}

/// The nearest instruction that has to do with Reg, if it is an access.
MachineInstr *BedrockAddressUpdate::findAccess(MachineInstr &Update,
                                               Register Reg, bool Forward) {
  constexpr unsigned Limit = 64;
  MachineBasicBlock &MBB = *Update.getParent();
  MachineBasicBlock::iterator I = Update;
  for (unsigned Count = 0; Count != Limit;) {
    if (Forward ? ++I == MBB.end() : I == MBB.begin())
      return nullptr;
    if (!Forward)
      --I;
    if (I->isDebugInstr())
      continue;
    ++Count;
    // Unwind information describes the registers at this place.
    if (I->isCFIInstruction() || I->isInlineAsm())
      return nullptr;
    if (I->readsRegister(Reg, TRI) || I->modifiesRegister(Reg, TRI))
      return I->mayLoadOrStore() && !I->isCall() && !I->isPseudo() ? &*I
                                                                   : nullptr;
  }
  return nullptr;
}

/// Let an EA of the access do the step, if it can. The access uses the value of
/// the register after the step if it is after it now, or else the value before.
bool BedrockAddressUpdate::moveInto(MachineInstr &Access, const Step &S,
                                    bool AccessIsAfter) {
  using BedrockISA::EAUpdate;
  if (Access.modifiesRegister(S.Reg, TRI) ||
      count_if(Access.operands(), [&](const MachineOperand &MO) {
        return MO.isReg() && MO.getReg() == S.Reg;
      }) != 1)
    return false;

  for (unsigned High : {0, 1}) {
    unsigned OpNo = BedrockII::getEAOperand(Access.getDesc(), High);
    if (OpNo == BedrockII::NoOperand)
      continue;
    bool IsIndex =
        Access.getOperand(OpNo + BedrockII::EAIndex).getReg() == S.Reg;
    if (!IsIndex && Access.getOperand(OpNo + BedrockII::EABase).getReg() != S.Reg)
      continue;

    // An index counts accesses, and a base has the unit of the step.
    unsigned Type = Access.getDesc().operands()[OpNo].OperandType;
    unsigned Vectors = BedrockII::getAccessVectors(Type);
    bool HasBytes = !Vectors && Type != BedrockII::OPERAND_EA_PBYTES;
    if (S.IsVectors ? IsIndex || !Vectors : !IsIndex && !HasBytes)
      return false;
    int64_t Bytes = HasBytes
                        ? BedrockII::getAccessBytes(Access.getDesc(), OpNo)
                        : std::max(Vectors, 1u);
    if (S.Amount != (IsIndex ? 1 : Bytes) && S.Amount != -(IsIndex ? 1 : Bytes))
      return false;
    bool IsIncrement = S.Amount > 0;
    MachineOperand &Mode = Access.getOperand(OpNo + BedrockII::EAMode);
    MachineOperand &Disp = Access.getOperand(OpNo + BedrockII::EADisplacement);
    if (BedrockII::getEAUpdate(Mode.getImm()) != EAUpdate::None)
      return false;
    unsigned NewMode = BedrockII::makeEAMode(
        IsIndex ? (IsIncrement ? EAUpdate::IncrementIndex
                               : EAUpdate::DecrementIndex)
                : (IsIncrement ? EAUpdate::IncrementBase
                               : EAUpdate::DecrementBase),
        BedrockII::getEADisplacementBytes(Mode.getImm()));

    // An increment uses the value before it, and a decrement the value after.
    int64_t Adjustment = IsIncrement == AccessIsAfter ? Bytes : 0;
    if (Adjustment && (!Disp.isImm() || !HasBytes))
      return false;
    int64_t NewDisp = Disp.isImm() ? Disp.getImm() + Adjustment : 0;

    // Not every EA has a form that steps a register.
    MCInst EA;
    for (unsigned Part :
         {BedrockII::EASegment, BedrockII::EABase, BedrockII::EAIndex})
      EA.addOperand(MCOperand::createReg(Access.getOperand(OpNo + Part).getReg()));
    EA.addOperand(MCOperand::createImm(NewMode));
    // A symbol takes a displacement of at least 32 bits.
    EA.addOperand(MCOperand::createImm(Disp.isImm() ? NewDisp : INT32_MAX));
    if (!BedrockMC::encodeEA(EA, 0, *TRI))
      return false;

    Mode.setImm(NewMode);
    if (Disp.isImm())
      Disp.setImm(NewDisp);
    Access.getOperand(OpNo + (IsIndex ? BedrockII::EAIndex : BedrockII::EABase))
        .setIsKill(false);
    Access.addOperand(MachineOperand::CreateReg(S.Reg, /*isDef=*/true,
                                                /*isImp=*/true));
    return true;
  }
  return false;
}

bool BedrockAddressUpdate::runOnMachineFunction(MachineFunction &MF) {
  if (skipFunction(MF.getFunction()))
    return false;
  TRI = MF.getSubtarget().getRegisterInfo();
  bool Changed = false;
  for (MachineBasicBlock &MBB : MF) {
    for (MachineInstr &MI : make_early_inc_range(MBB)) {
      std::optional<Step> S = getStep(MI);
      if (!S || MI.getFlag(MachineInstr::FrameSetup) ||
          MI.getFlag(MachineInstr::FrameDestroy))
        continue;
      for (bool Forward : {false, true}) {
        MachineInstr *Access = findAccess(MI, S->Reg, Forward);
        if (!Access || !moveInto(*Access, *S, Forward))
          continue;
        // The register changes at another place now.
        MachineBasicBlock::iterator First = Forward ? MI : *Access;
        MachineBasicBlock::iterator Last = Forward ? *Access : MI;
        for (MachineInstr &Between : make_range(std::next(First), Last))
          if (Between.isDebugValue() && Between.hasDebugOperandForReg(S->Reg))
            Between.setDebugValueUndef();
        MI.eraseFromParent();
        Changed = true;
        break;
      }
    }
  }
  return Changed;
}
