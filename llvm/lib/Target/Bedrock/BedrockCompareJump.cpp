//===-- BedrockCompareJump.cpp - Join comparisons and their jumps ---------===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//
//
// CMPJcc and TESTJcc compare and jump, without FLAGS. DJcc and IJcc also step a
// register before they compare it.
// Their targets reach 32 KiB, which is less than Jcc reaches, so this pass runs
// last and uses them where the target is certainly near enough.
//
//===----------------------------------------------------------------------===//

#include "Bedrock.h"
#include "BedrockInstrInfo.h"
#include "BedrockSubtarget.h"
#include "llvm/CodeGen/MachineFunctionPass.h"
#include "llvm/InitializePasses.h"
#include "llvm/Support/MathExtras.h"
#include <optional>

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
    return Bedrock::TESTJcc_regs_##LETTER##_I8;                                \
    IMMEDIATE(LETTER, I8)                                                      \
    IMMEDIATE(LETTER, I16)                                                     \
    IMMEDIATE(LETTER, I32)
#define IMMEDIATE(LETTER, WIDTH)                                               \
  case Bedrock::CMP_imm_reg_##LETTER##_##WIDTH:                                \
    return Bedrock::CMPJcc_imm_reg_##LETTER##_##WIDTH##_I8;
    SIZE(L)
    SIZE(Q)
#undef IMMEDIATE
#undef SIZE
  }
}

/// The instruction whose flags only the jump uses, or null.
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
    if (I->modifiesRegister(Bedrock::FLAGS, TRI))
      return &*I;
    if (I->readsRegister(Bedrock::FLAGS, TRI))
      return nullptr;
  }
  return nullptr;
}

static bool isModifiedBetween(Register Reg, const MachineInstr &From,
                              const MachineInstr &To,
                              const TargetRegisterInfo *TRI) {
  return any_of(make_range(std::next(From.getIterator()), To.getIterator()),
                [&](const MachineInstr &MI) {
                  return MI.modifiesRegister(Reg, TRI);
                });
}

static void clearKillsBetween(Register Reg, MachineInstr &From,
                              MachineInstr &To, const TargetRegisterInfo *TRI) {
  for (MachineInstr &MI :
       make_range(std::next(From.getIterator()), To.getIterator()))
    MI.clearRegisterKills(Reg, TRI);
}

/// Uses TESTJcc at size B or W for a test of the low byte or word and a jump.
static bool joinLowTest(MachineInstr &Test, MachineInstr &Jump,
                        const TargetInstrInfo &TII,
                        const TargetRegisterInfo *TRI) {
  switch (Test.getOpcode()) {
  default:
    return false;
  case Bedrock::TEST_imm_reg_L_I16:
  case Bedrock::TEST_imm_reg_L_I32:
  case Bedrock::TEST_imm_reg_Q_I16:
  case Bedrock::TEST_imm_reg_Q_I32:
    break;
  }
  // The sign is that of another bit.
  unsigned Cond = Jump.getOperand(0).getImm();
  if (Cond != BedrockMC::COND_EQ && Cond != BedrockMC::COND_NE)
    return false;
  if (!Test.getOperand(0).isImm())
    return false;
  unsigned Opcode;
  if (Test.getOperand(0).getImm() == 0xff)
    Opcode = Bedrock::TESTJcc_regs_bw_B_I8;
  else if (Test.getOperand(0).getImm() == 0xffff)
    Opcode = Bedrock::TESTJcc_regs_bw_W_I8;
  else
    return false;
  Register Reg = Test.getOperand(1).getReg();
  if (isModifiedBetween(Reg, Test, Jump, TRI))
    return false;
  clearKillsBetween(Reg, Test, Jump, TRI);
  BuildMI(*Jump.getParent(), Jump, Jump.getDebugLoc(), TII.get(Opcode))
      .addImm(Cond)
      .addReg(Reg)
      .addReg(Reg)
      .add(Jump.getOperand(1));
  Test.eraseFromParent();
  Jump.eraseFromParent();
  return true;
}

/// Uses CMPJcc or TESTJcc for a comparison and a jump.
static bool joinComparison(MachineInstr &Comparison, MachineInstr &Jump,
                           const TargetInstrInfo &TII,
                           const TargetRegisterInfo *TRI) {
  unsigned Opcode = getJoinedOpcode(Comparison.getOpcode());
  if (!Opcode)
    return joinLowTest(Comparison, Jump, TII, TRI);
  for (const MachineOperand &MO : Comparison.explicit_uses())
    if (MO.isReg() && isModifiedBetween(MO.getReg(), Comparison, Jump, TRI))
      return false;
  for (const MachineOperand &MO : Comparison.explicit_uses())
    if (MO.isReg())
      clearKillsBetween(MO.getReg(), Comparison, Jump, TRI);
  BuildMI(*Jump.getParent(), Jump, Jump.getDebugLoc(), TII.get(Opcode))
      .add(Jump.getOperand(0))
      .add(Comparison.getOperand(0))
      .add(Comparison.getOperand(1))
      .add(Jump.getOperand(1));
  Comparison.eraseFromParent();
  Jump.eraseFromParent();
  return true;
}

namespace {
/// A comparison of the value that a register has before or after a step.
struct Count {
  Register Counter;
  Register Bound; // For a count up.
  unsigned Cond;  // The condition of DJcc or IJcc.
};
} // end anonymous namespace

/// The condition that is true for (R, L) when Cond is true for (L, R).
static std::optional<unsigned> swapOperands(unsigned Cond) {
  switch (Cond) {
  case BedrockMC::COND_EQ:
  case BedrockMC::COND_NE:
    return Cond;
  case BedrockMC::COND_LT:
    return BedrockMC::COND_GT;
  case BedrockMC::COND_GT:
    return BedrockMC::COND_LT;
  case BedrockMC::COND_LE:
    return BedrockMC::COND_GE;
  case BedrockMC::COND_GE:
    return BedrockMC::COND_LE;
  case BedrockMC::COND_ULT:
    return BedrockMC::COND_UGT;
  case BedrockMC::COND_UGT:
    return BedrockMC::COND_ULT;
  case BedrockMC::COND_ULE:
    return BedrockMC::COND_UGE;
  case BedrockMC::COND_UGE:
    return BedrockMC::COND_ULE;
  default:
    return std::nullopt;
  }
}

/// The condition of DJcc, which compares the old value with 1, that is the same
/// as Cond for a comparison of the old or the new value with an immediate.
static std::optional<unsigned> getDecrementCond(unsigned Cond, int64_t Imm,
                                                bool IsNew) {
  if (!IsNew && Imm == 1)
    return Cond;
  if (!IsNew && Imm == 0) {
    switch (Cond) {
    case BedrockMC::COND_NE:
    case BedrockMC::COND_UGT:
      return BedrockMC::COND_UGE;
    case BedrockMC::COND_EQ:
    case BedrockMC::COND_ULE:
      return BedrockMC::COND_ULT;
    case BedrockMC::COND_GT:
      return BedrockMC::COND_GE;
    case BedrockMC::COND_LE:
      return BedrockMC::COND_LT;
    default:
      return std::nullopt;
    }
  }
  if (IsNew && Imm == 0) {
    switch (Cond) {
    case BedrockMC::COND_NE:
    case BedrockMC::COND_EQ:
    case BedrockMC::COND_PL:
    case BedrockMC::COND_MI:
      return Cond;
    case BedrockMC::COND_GE:
      return BedrockMC::COND_PL;
    case BedrockMC::COND_LT:
      return BedrockMC::COND_MI;
    default:
      return std::nullopt;
    }
  }
  if (IsNew && Imm == -1) {
    switch (Cond) {
    case BedrockMC::COND_NE:
      return BedrockMC::COND_UGE;
    case BedrockMC::COND_EQ:
      return BedrockMC::COND_ULT;
    case BedrockMC::COND_GT:
      return BedrockMC::COND_PL;
    case BedrockMC::COND_LE:
      return BedrockMC::COND_MI;
    default:
      return std::nullopt;
    }
  }
  return std::nullopt;
}

/// Uses DJcc or IJcc for a step, a comparison and a jump. The step can be before
/// or after the comparison.
static bool joinStep(MachineInstr &Comparison, MachineInstr &Jump,
                     const TargetInstrInfo &TII,
                     const TargetRegisterInfo *TRI) {
  unsigned Cond = Jump.getOperand(0).getImm();
  bool IsQ = false, IsTest = false, HasImm = false;
  switch (Comparison.getOpcode()) {
  default:
    return false;
  case Bedrock::CMP_reg_reg_Q:
    IsQ = true;
    break;
  case Bedrock::CMP_reg_reg_L:
    break;
  case Bedrock::TEST_reg_reg_Q:
    IsQ = IsTest = true;
    break;
  case Bedrock::TEST_reg_reg_L:
    IsTest = true;
    break;
  case Bedrock::CMP_imm_reg_Q_I8:
    IsQ = HasImm = true;
    break;
  case Bedrock::CMP_imm_reg_L_I8:
    HasImm = true;
    break;
  }
  const MachineOperand &RHS = Comparison.getOperand(0);
  const MachineOperand &LHS = Comparison.getOperand(1);
  if (IsTest && RHS.getReg() != LHS.getReg())
    return false;
  if (HasImm && !RHS.isImm())
    return false;
  unsigned Decrement = IsQ ? Bedrock::DEC_reg_Q : Bedrock::DEC_reg_L;
  unsigned Increment = IsQ ? Bedrock::INC_reg_Q : Bedrock::INC_reg_L;

  // The last instruction that uses Counter before the jump, if it steps it.
  auto FindStep = [&](Register Counter, unsigned Opcode,
                      bool &IsNew) -> MachineInstr * {
    IsNew = false;
    MachineBasicBlock::iterator I = Jump;
    while (I != Jump.getParent()->begin()) {
      --I;
      if (&*I == &Comparison) {
        IsNew = true;
        continue;
      }
      if (I->isDebugInstr())
        continue;
      if (I->getOpcode() == Opcode && I->getOperand(0).getReg() == Counter)
        return &*I;
      if (I->readsRegister(Counter, TRI) || I->modifiesRegister(Counter, TRI))
        return nullptr;
    }
    return nullptr;
  };

  MachineInstr *Step = nullptr;
  Count C;
  bool IsNew;
  if (IsTest || HasImm) {
    C.Counter = LHS.getReg();
    Step = FindStep(C.Counter, Decrement, IsNew);
    if (!Step)
      return false;
    int64_t Imm = 0;
    if (HasImm)
      Imm = IsQ ? RHS.getImm() : SignExtend64<32>(RHS.getImm());
    std::optional<unsigned> New = getDecrementCond(Cond, Imm, IsNew);
    if (!New)
      return false;
    C.Cond = *New;
  } else {
    for (bool Swap : {false, true}) {
      C.Counter = (Swap ? RHS : LHS).getReg();
      C.Bound = (Swap ? LHS : RHS).getReg();
      std::optional<unsigned> New = Swap ? swapOperands(Cond) : Cond;
      if (!New || C.Counter == C.Bound ||
          isModifiedBetween(C.Bound, Comparison, Jump, TRI))
        continue;
      C.Cond = *New;
      Step = FindStep(C.Counter, Increment, IsNew);
      if (Step && IsNew)
        break;
      Step = nullptr;
    }
    if (!Step)
      return false;
  }

  // The step is now after the debug values that show its result.
  for (MachineInstr &Between :
       make_range(std::next(Step->getIterator()), Jump.getIterator()))
    if (Between.isDebugValue() && Between.hasDebugOperandForReg(C.Counter))
      Between.setDebugValueUndef();
  unsigned Opcode;
  if (C.Bound)
    Opcode = IsQ ? Bedrock::IJcc_rel_Q_I8 : Bedrock::IJcc_rel_L_I8;
  else
    Opcode = IsQ ? Bedrock::DJcc_rel_Q_I8 : Bedrock::DJcc_rel_L_I8;
  auto MIB = BuildMI(*Jump.getParent(), Jump, Jump.getDebugLoc(),
                     TII.get(Opcode), C.Counter)
                 .addImm(C.Cond)
                 .addReg(C.Counter);
  if (C.Bound) {
    clearKillsBetween(C.Bound, Comparison, Jump, TRI);
    MIB.addReg(C.Bound);
  }
  MIB.add(Jump.getOperand(1));
  Step->eraseFromParent();
  Comparison.eraseFromParent();
  Jump.eraseFromParent();
  return true;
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
      if (Comparison)
        Changed |= joinStep(*Comparison, Jump, TII, TRI) ||
                   joinComparison(*Comparison, Jump, TII, TRI);
    }
  }
  return Changed;
}
