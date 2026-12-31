//===-- BedrockTargetMachine.cpp - Bedrock target machine -----------------===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//

#include "BedrockTargetMachine.h"
#include "Bedrock.h"
#include "BedrockMachineFunctionInfo.h"
#include "BedrockTargetTransformInfo.h"
#include "TargetInfo/BedrockTargetInfo.h"
#include "llvm/BinaryFormat/ELF.h"
#include "llvm/CodeGen/Passes.h"
#include "llvm/CodeGen/TargetLoweringObjectFileImpl.h"
#include "llvm/CodeGen/TargetPassConfig.h"
#include "llvm/MC/MCExpr.h"
#include "llvm/MC/TargetRegistry.h"
#include "llvm/Support/Compiler.h"
#include "llvm/Support/MathExtras.h"
#include "llvm/Transforms/Scalar.h"

using namespace llvm;

extern "C" LLVM_ABI LLVM_EXTERNAL_VISIBILITY void
LLVMInitializeBedrockTarget() {
  RegisterTargetMachine<BedrockTargetMachine> X(getTheBedrockTarget());
  PassRegistry &PR = *PassRegistry::getPassRegistry();
  initializeBedrockAddressUpdatePass(PR);
  initializeBedrockAsmPrinterPass(PR);
  initializeBedrockBranchConditionsPass(PR);
  initializeBedrockCompareJumpPass(PR);
  initializeBedrockGatherScatterPass(PR);
  initializeBedrockLoopBoundPass(PR);
  initializeBedrockPredicateLoopPass(PR);
  initializeBedrockZeroExtensionPass(PR);
  initializeBedrockDAGToDAGISelLegacyPass(PR);
}

// The tiny and kernel models are the low and high code models of the psABI.
namespace {
class BedrockTargetObjectFile : public TargetLoweringObjectFileELF {
public:
  // An instruction can be at any address.
  unsigned getTextSectionAlignment() const override { return 1; }

  // What DW_OP_form_tls_address takes.
  const MCExpr *getDebugThreadLocalSymbol(const MCSymbol *Sym) const override {
    return MCSymbolRefExpr::create(Sym, ELF::R_BEDROCK_TLS_MODULE_OFFSET64,
                                   getContext());
  }
};
} // end anonymous namespace

BedrockTargetMachine::BedrockTargetMachine(const Target &T, const Triple &TT,
                                           StringRef CPU, StringRef FS,
                                           const TargetOptions &Options,
                                           std::optional<Reloc::Model> RM,
                                           std::optional<CodeModel::Model> CM,
                                           CodeGenOptLevel OL, bool JIT)
    : CodeGenTargetMachineImpl(T, TT.computeDataLayout(), TT, CPU, FS, Options,
                               RM.value_or(Reloc::Static),
                               CM.value_or(CodeModel::Small), OL),
      TLOF(std::make_unique<BedrockTargetObjectFile>()) {
  initAsmInfo();
  setMachineOutliner(true);
  setSupportsDefaultOutlining(true);
}

const BedrockSubtarget *
BedrockTargetMachine::getSubtargetImpl(const Function &F) const {
  auto Get = [&](StringRef Name, const std::string &Default) {
    Attribute A = F.getFnAttribute(Name);
    return A.isValid() ? A.getValueAsString().str() : Default;
  };
  std::string CPU = Get("target-cpu", TargetCPU);
  std::string FS = Get("target-features", TargetFS);
  if (CPU.empty())
    CPU = "generic";

  auto &Subtarget = SubtargetMap[CPU + FS];
  if (!Subtarget) {
    resetTargetOptions(F);
    Subtarget = std::make_unique<BedrockSubtarget>(TargetTriple, CPU, FS, *this);
  }
  return Subtarget.get();
}

TargetTransformInfo
BedrockTargetMachine::getTargetTransformInfo(const Function &F) const {
  return TargetTransformInfo(std::make_unique<BedrockTTIImpl>(this, F));
}

MachineFunctionInfo *BedrockTargetMachine::createMachineFunctionInfo(
    BumpPtrAllocator &Allocator, const Function &F,
    const TargetSubtargetInfo *STI) const {
  return BedrockMachineFunctionInfo::create<BedrockMachineFunctionInfo>(
      Allocator, F, STI);
}

namespace {
class BedrockPassConfig : public TargetPassConfig {
public:
  BedrockPassConfig(BedrockTargetMachine &TM, PassManagerBase &PM)
      : TargetPassConfig(TM, PM) {}

  void addIRPasses() override {
    addPass(createAtomicExpandLegacyPass());
    addPass(createBedrockGatherScatterPass());
    if (getOptLevel() != CodeGenOptLevel::None) {
      // Before the pass that chooses the addresses of loops.
      addPass(createBedrockPredicateLoopPass());
      addPass(createInterleavedAccessPass());
      // An address in a register takes a displacement of 8 or 16 bits, and the
      // address of a symbol takes 32. So the globals that a function uses
      // together go into one, and their accesses share its address.
      addPass(createGlobalMergePass(TM, /*MaximalOffset=*/maxIntN(16),
                                    /*OnlyOptimizeForSize=*/false,
                                    /*MergeExternalByDefault=*/true));
      addPass(createConstantHoistingPass(/*HoistGEP=*/true));
    }
    TargetPassConfig::addIRPasses();
    if (getOptLevel() != CodeGenOptLevel::None)
      addPass(createBedrockBranchConditionsPass());
  }
  bool addPreISel() override {
    if (getOptLevel() != CodeGenOptLevel::None) {
      addPass(createHardwareLoopsLegacyPass());
      addPass(createBedrockLoopBoundPass());
    }
    return false;
  }
  bool addInstSelector() override {
    addPass(createBedrockISelDag(getTM<BedrockTargetMachine>(), getOptLevel()));
    return false;
  }
  void addMachineSSAOptimization() override {
    addPass(createBedrockZeroExtensionPass());
    TargetPassConfig::addMachineSSAOptimization();
  }
  void addPreEmitPass() override {
    if (getOptLevel() != CodeGenOptLevel::None)
      addPass(createBedrockAddressUpdatePass());
    // This also gives a loop its PLOOP.
    addPass(createBedrockCompareJumpPass());
  }
};
} // namespace

TargetPassConfig *BedrockTargetMachine::createPassConfig(PassManagerBase &PM) {
  return new BedrockPassConfig(*this, PM);
}
