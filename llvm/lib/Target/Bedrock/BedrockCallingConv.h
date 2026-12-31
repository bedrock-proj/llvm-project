//===-- BedrockCallingConv.h - How the C ABI passes arguments - -*- C++ -*-===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//

#ifndef LLVM_LIB_TARGET_BEDROCK_BEDROCKCALLINGCONV_H
#define LLVM_LIB_TARGET_BEDROCK_BEDROCKCALLINGCONV_H

#include "MCTargetDesc/BedrockMCTargetDesc.h"
#include "llvm/CodeGen/CallingConvLower.h"

namespace llvm {

/// The numbers of the C ABI that the specification gives.
namespace BedrockCABI {

#define BEDROCK_C_CALLING_CONVENTION(STACK_POINTER, GROWTH, ENTRY_ALIGNMENT,   \
                                     FIRST_ARGUMENT_OFFSET, ARGUMENT_SLOT,     \
                                     SRET_REGISTER, RED_ZONE)                  \
  inline constexpr unsigned EntryAlignment = ENTRY_ALIGNMENT;                  \
  /** From SP at the entry of the callee. */                                   \
  inline constexpr unsigned FirstArgumentOffset = FIRST_ARGUMENT_OFFSET;       \
  inline constexpr unsigned ArgumentSlot = ARGUMENT_SLOT;                      \
  inline constexpr MCPhysReg StructReturnRegister = Bedrock::SRET_REGISTER;
#include "llvm/TargetParser/BedrockGenCABI.inc"
#undef BEDROCK_C_CALLING_CONVENTION

/// The bytes that CALL pushes.
inline constexpr unsigned ReturnAddress = 8;

} // namespace BedrockCABI

/// The registers that the arguments so far have used.
class BedrockCCState : public CCState {
public:
  using CCState::CCState;

  /// How many of the argument registers of each class are gone, in their order.
  /// An argument that does not fit takes all that are left.
  unsigned UsedGeneralRegisters = 0;
  unsigned UsedFloatingRegisters = 0;
  unsigned UsedVectorRegisters = 0;
  unsigned UsedPredicateRegisters = 0;

  /// The vectors of the current argument so far.
  unsigned PendingVectors = 0;

  /// Where the parts of the current argument that are left go, last part first.
  SmallVector<CCValAssign, 3> RemainingParts;
};

/// If a type is a structure of two to four equal vectors.
bool isVectorTuple(const Type *Ty);

/// A CCAssignFn. State is a BedrockCCState.
bool CC_Bedrock(unsigned ValNo, MVT ValVT, MVT LocVT,
                CCValAssign::LocInfo LocInfo, ISD::ArgFlagsTy Flags,
                Type *OrigTy, CCState &State);

} // namespace llvm

#endif // LLVM_LIB_TARGET_BEDROCK_BEDROCKCALLINGCONV_H
