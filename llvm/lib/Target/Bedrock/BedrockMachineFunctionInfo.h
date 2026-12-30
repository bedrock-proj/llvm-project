//===-- BedrockMachineFunctionInfo.h - What a function needs to remember  -*- C++ -*-===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//

#ifndef LLVM_LIB_TARGET_BEDROCK_BEDROCKMACHINEFUNCTIONINFO_H
#define LLVM_LIB_TARGET_BEDROCK_BEDROCKMACHINEFUNCTIONINFO_H

#include "llvm/ADT/DenseMap.h"
#include "llvm/CodeGen/MachineFunction.h"
#include "llvm/CodeGen/Register.h"
#include <optional>

namespace llvm {

class BedrockMachineFunctionInfo final : public MachineFunctionInfo {
public:
  /// Where the caller wants a returned structure. The function returns it.
  Register StructReturn;

  /// The first unnamed argument of a variadic function.
  std::optional<int> VarArgsFrameIndex;

  /// The arguments that the caller zero-extends, with their sizes in bits.
  DenseMap<Register, unsigned> ZeroExtendedArguments;

  /// The size of the area for vectors and predicates, in bytes for each vscale.
  uint64_t ScalableBytes = 0;

  BedrockMachineFunctionInfo(const Function &F,
                             const TargetSubtargetInfo *STI) {}

  MachineFunctionInfo *
  clone(BumpPtrAllocator &Allocator, MachineFunction &DestMF,
        const DenseMap<MachineBasicBlock *, MachineBasicBlock *> &Src2DstMBB)
      const override {
    return DestMF.cloneInfo<BedrockMachineFunctionInfo>(*this);
  }
};

} // namespace llvm

#endif // LLVM_LIB_TARGET_BEDROCK_BEDROCKMACHINEFUNCTIONINFO_H
