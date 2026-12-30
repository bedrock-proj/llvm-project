//===-- BedrockFrameLowering.h - Bedrock stack frames --------- -*- C++ -*-===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//

#ifndef LLVM_LIB_TARGET_BEDROCK_BEDROCKFRAMELOWERING_H
#define LLVM_LIB_TARGET_BEDROCK_BEDROCKFRAMELOWERING_H

#include "MCTargetDesc/BedrockMCTargetDesc.h"
#include "llvm/CodeGen/TargetFrameLowering.h"

namespace llvm {

class BedrockSubtarget;
class CFIInstBuilder;

/// The frame of a function, from high to low addresses:
///
///   the stack arguments          entry SP + 16
///   the return address           entry SP, a multiple of 16
///   the saved registers          pushed, the frame pointer first
///   the vectors and predicates   a size that VLEN gives, the saved ones last
///   the local objects
///   the area for calls, 16n + 8  SP
///
/// CALL pushes 8 bytes, which makes SP a multiple of 16 in the callee. The last
/// 8 bytes of the area hold no argument, so they can hold what is above when no
/// call has stack arguments. When SP
/// changes in the body, each call makes its area instead. The body then uses
/// the frame pointer.
class BedrockFrameLowering : public TargetFrameLowering {
public:
  /// The address of the frame record: the frame pointer of the caller, and the
  /// return address above it.
  static constexpr MCPhysReg FramePointer = Bedrock::R15;
  /// SP at the end of the prologue, rounded down for an object that needs more
  /// than 16 bytes.
  static constexpr MCPhysReg BasePointer = Bedrock::R14;

  /// The bytes of a vector and of a packed predicate for each vscale, which is
  /// VLEN / 128.
  static constexpr unsigned VectorBytes = 16;
  static constexpr unsigned PredicateBytes = 2;

  BedrockFrameLowering();

  /// If a local object needs more alignment than SP has.
  bool isRealigned(const MachineFunction &MF) const;

  /// If the function addresses its local objects from BasePointer.
  bool hasBasePointer(const MachineFunction &MF) const;

  /// Add so many bytes for each vscale to a general register.
  void addScalable(MachineBasicBlock &MBB, MachineBasicBlock::iterator I,
                   const DebugLoc &DL, Register Reg, int64_t Amount,
                   MachineInstr::MIFlag Flag = MachineInstr::NoFlags) const;

  /// The call frame information of a function at its entry, where the return
  /// address is at SP.
  static void emitEntryCFI(CFIInstBuilder &CFI);

  void emitPrologue(MachineFunction &MF, MachineBasicBlock &MBB) const override;
  void emitEpilogue(MachineFunction &MF, MachineBasicBlock &MBB) const override;
  bool
  assignCalleeSavedSpillSlots(MachineFunction &MF,
                              const TargetRegisterInfo *TRI,
                              std::vector<CalleeSavedInfo> &CSI) const override;
  bool
  spillCalleeSavedRegisters(MachineBasicBlock &MBB,
                            MachineBasicBlock::iterator I,
                            ArrayRef<CalleeSavedInfo> CSI,
                            const TargetRegisterInfo *TRI) const override;
  bool
  restoreCalleeSavedRegisters(MachineBasicBlock &MBB,
                              MachineBasicBlock::iterator I,
                              MutableArrayRef<CalleeSavedInfo> CSI,
                              const TargetRegisterInfo *TRI) const override;
  void determineCalleeSaves(MachineFunction &MF, BitVector &SavedRegs,
                            RegScavenger *RS) const override;
  MachineBasicBlock::iterator
  eliminateCallFramePseudoInstr(MachineFunction &MF, MachineBasicBlock &MBB,
                                MachineBasicBlock::iterator MI) const override;
  StackOffset getFrameIndexReference(const MachineFunction &MF, int FI,
                                     Register &FrameReg) const override;
  bool hasReservedCallFrame(const MachineFunction &MF) const override;
  void orderFrameObjects(const MachineFunction &MF,
                         SmallVectorImpl<int> &Objects) const override;
  void processFunctionBeforeFrameFinalized(MachineFunction &MF,
                                           RegScavenger *RS) const override;
  bool canUseAsPrologue(const MachineBasicBlock &MBB) const override;
  bool canUseAsEpilogue(const MachineBasicBlock &MBB) const override;
  bool isSupportedStackID(TargetStackID::Value ID) const override {
    return ID == TargetStackID::Default || ID == TargetStackID::ScalableVector;
  }
  TargetStackID::Value getStackIDForScalableVectors() const override {
    return TargetStackID::ScalableVector;
  }
  bool targetHandlesStackFrameRounding() const override { return true; }

protected:
  bool hasFPImpl(const MachineFunction &MF) const override;

private:
  /// Whether to save or to restore the vectors and predicates of the caller.
  enum class Move { Save, Restore };
  /// Access them in the order of their addresses, with one register that starts
  /// at the bottom of the area for vectors. Returns how far that register is
  /// below the top of the area then.
  int64_t moveScalable(MachineBasicBlock &MBB, MachineBasicBlock::iterator I,
                       const DebugLoc &DL, Register Address, Move Which,
                       MachineInstr::MIFlag Flag) const;
  /// From the return address to SP at the end of the prologue.
  uint64_t getFrameBytes(const MachineFunction &MF) const;
  void adjustSP(MachineBasicBlock &MBB, MachineBasicBlock::iterator I,
                const DebugLoc &DL, int64_t Amount,
                MachineInstr::MIFlag Flag = MachineInstr::NoFlags) const;
};

} // namespace llvm

#endif // LLVM_LIB_TARGET_BEDROCK_BEDROCKFRAMELOWERING_H
