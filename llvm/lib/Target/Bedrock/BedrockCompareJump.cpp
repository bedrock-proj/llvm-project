//===-- BedrockCompareJump.cpp - Join comparisons and their jumps ---------===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//
//
// CMPJcc and TESTJcc compare two registers and jump, without FLAGS. Their
// targets reach 32 KiB, which is less than Jcc reaches, so this pass runs last
// and uses them where the target is certainly near enough.
//
//===----------------------------------------------------------------------===//

#include "Bedrock.h"
#include "BedrockInstrInfo.h"
#include "BedrockSubtarget.h"
#include "llvm/CodeGen/MachineFunctionPass.h"
#include "llvm/InitializePasses.h"

using namespace llvm;

#define DEBUG_TYPE "bedrock-compare-jump"
#define PASS_NAME "Bedrock compare and jump"

namespace {

class BedrockCompareJump : public MachineFunctionPass {
public:
  static char ID;
  BedrockCompareJump() : MachineFunctionPass(ID) {}

  bool runOnMachineFunction(MachineFunction &MF) override;
  StringRef getPassName() const override { return PASS_NAME; }
  MachineFunctionProperties getRequiredProperties() const override {
    return MachineFunctionProperties().setNoVRegs();
  }
  void getAnalysisUsage(AnalysisUsage &AU) const override {
    AU.setPreservesCFG();
    MachineFunctionPass::getAnalysisUsage(AU);
  }
};

} // end anonymous namespace

char BedrockCompareJump::ID = 0;

INITIALIZE_PASS(BedrockCompareJump, DEBUG_TYPE, PASS_NAME, false, false)

FunctionPass *llvm::createBedrockCompareJumpPass() {
  return new BedrockCompareJump();
}

/// The instruction that does this comparison and a jump, or 0.
static unsigned getJoinedOpcode(unsigned Opcode) {
  switch (Opcode) {
  default:
    return 0;
#define SIZE(LETTER)                                                           \
  case Bedrock::CMP_reg_reg_##LETTER:                                          \
    return Bedrock::CMPJcc_regs_##LETTER##_I8;                                 \
  case Bedrock::TEST_reg_reg_##LETTER:                                         \
    return Bedrock::TESTJcc_regs_##LETTER##_I8;
    SIZE(L)
    SIZE(Q)
#undef SIZE
  }
}

/// The comparison whose flags the jump uses, if it can move to the jump and
/// nothing else uses them.
static MachineInstr *findComparison(MachineInstr &Jump,
                                    const TargetRegisterInfo *TRI) {
  MachineBasicBlock &MBB = *Jump.getParent();
  for (const MachineInstr &After :
       make_range(std::next(Jump.getIterator()), MBB.instr_end()))
    if (After.readsRegister(Bedrock::FLAGS, TRI))
      return nullptr;
  for (const MachineBasicBlock *Next : MBB.successors())
    if (Next->isLiveIn(Bedrock::FLAGS))
      return nullptr;

  MachineBasicBlock::iterator I = Jump;
  while (I != MBB.begin()) {
    --I;
    if (I->isDebugInstr())
      continue;
    if (I->modifiesRegister(Bedrock::FLAGS, TRI)) {
      if (!getJoinedOpcode(I->getOpcode()))
        return nullptr;
      // Its registers must have the same values at the jump.
      for (const MachineInstr &Between :
           make_range(std::next(I->getIterator()), Jump.getIterator()))
        for (const MachineOperand &MO : I->explicit_uses())
          if (Between.modifiesRegister(MO.getReg(), TRI))
            return nullptr;
      return &*I;
    }
    if (I->readsRegister(Bedrock::FLAGS, TRI))
      return nullptr;
  }
  return nullptr;
}

bool BedrockCompareJump::runOnMachineFunction(MachineFunction &MF) {
  if (skipFunction(MF.getFunction()))
    return false;
  const auto &TII = *MF.getSubtarget<BedrockSubtarget>().getInstrInfo();
  const TargetRegisterInfo *TRI = MF.getSubtarget().getRegisterInfo();

  // Where each block starts if everything before it has its greatest size.
  MF.RenumberBlocks();
  SmallVector<uint64_t> Starts;
  uint64_t Size = 0;
  for (const MachineBasicBlock &MBB : MF) {
    Size += MBB.getAlignment().value() - 1;
    Starts.push_back(Size);
    for (const MachineInstr &MI : MBB)
      Size += TII.getInstSizeInBytes(MI);
  }
  Starts.push_back(Size);

  bool Changed = false;
  for (MachineBasicBlock &MBB : MF) {
    for (MachineInstr &Jump : make_early_inc_range(MBB.terminators())) {
      if (Jump.getOpcode() != Bedrock::Jcc_rel_I16)
        continue;
      // The distance is at most that between the ends of the two blocks.
      MachineBasicBlock &Target = *Jump.getOperand(1).getMBB();
      unsigned From = MBB.getNumber(), To = Target.getNumber();
      uint64_t Distance = From < To ? Starts[To] - Starts[From]
                                    : Starts[From + 1] - Starts[To];
      if (!isInt<16>(Distance))
        continue;
      MachineInstr *Comparison = findComparison(Jump, TRI);
      if (!Comparison)
        continue;
      for (MachineInstr &Between :
           make_range(std::next(Comparison->getIterator()), Jump.getIterator()))
        for (const MachineOperand &MO : Comparison->explicit_uses())
          Between.clearRegisterKills(MO.getReg(), TRI);
      BuildMI(MBB, Jump, Jump.getDebugLoc(),
              TII.get(getJoinedOpcode(Comparison->getOpcode())))
          .add(Jump.getOperand(0))
          .add(Comparison->getOperand(0))
          .add(Comparison->getOperand(1))
          .addMBB(&Target);
      Comparison->eraseFromParent();
      Jump.eraseFromParent();
      Changed = true;
    }
  }
  return Changed;
}
