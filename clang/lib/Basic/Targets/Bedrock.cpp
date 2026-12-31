//===--- Bedrock.cpp - Implement Bedrock target feature support -----------===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//

#include "Bedrock.h"
#include "clang/Basic/MacroBuilder.h"
#include "clang/Basic/TargetBuiltins.h"

using namespace clang;
using namespace clang::targets;

static constexpr int NumBuiltins =
    clang::Bedrock::FirstVectorBuiltin - Builtin::FirstTSBuiltin;
static constexpr int NumVectorBuiltins =
    clang::Bedrock::LastTSBuiltin - clang::Bedrock::FirstVectorBuiltin;

#define GET_BUILTIN_STR_TABLE
#include "clang/Basic/BuiltinsBedrock.inc"
#undef GET_BUILTIN_STR_TABLE

static constexpr Builtin::Info BuiltinInfos[] = {
#define GET_BUILTIN_INFOS
#include "clang/Basic/BuiltinsBedrock.inc"
#undef GET_BUILTIN_INFOS
};
static_assert(std::size(BuiltinInfos) == NumBuiltins);

namespace vector {
#define GET_BEDROCK_VECTOR_STR_TABLE
#include "clang/Basic/bedrock_vector_builtins.inc"
#undef GET_BEDROCK_VECTOR_STR_TABLE

static constexpr Builtin::Info BuiltinInfos[] = {
#define GET_BEDROCK_VECTOR_INFOS
#include "clang/Basic/bedrock_vector_builtins.inc"
#undef GET_BEDROCK_VECTOR_INFOS
};
static_assert(std::size(BuiltinInfos) == NumVectorBuiltins);
} // namespace vector

llvm::SmallVector<Builtin::InfosShard>
BedrockTargetInfo::getTargetBuiltins() const {
  return {{&BuiltinStrings, BuiltinInfos},
          {&vector::BuiltinStrings, vector::BuiltinInfos}};
}

const char *const BedrockTargetInfo::GCCRegNames[] = {
    "r0",  "r1",  "r2",  "r3",  "r4",  "r5",  "r6",  "r7",  "r8",  "r9", "r10",
    "r11", "r12", "r13", "r14", "r15", "f0",  "f1",  "f2",  "f3",  "f4",  "f5",
    "f6",  "f7",  "f8",  "f9",  "f10", "f11", "f12", "f13", "f14", "f15"};

ArrayRef<const char *> BedrockTargetInfo::getGCCRegNames() const {
  return llvm::ArrayRef(GCCRegNames);
}

const TargetInfo::GCCRegAlias BedrockTargetInfo::GCCRegAliases[] = {
    {{"fp"}, "r15"},
};

ArrayRef<TargetInfo::GCCRegAlias> BedrockTargetInfo::getGCCRegAliases() const {
  return llvm::ArrayRef(GCCRegAliases);
}

static constexpr llvm::StringLiteral ExtensionNames[] = {
    "fptransa", "vector", "vectorfp", "wait", "cfi"};

void BedrockTargetInfo::getTargetDefines(const LangOptions &Opts,
                                         MacroBuilder &Builder) const {
  Builder.defineMacro("__bedrock__");
  Builder.defineMacro("__BEDROCK__");
  Builder.defineMacro("__bedrock_c_abi", "1");
  Builder.defineMacro("__FP_FAST_FMA", "1");
  Builder.defineMacro("__FP_FAST_FMAF", "1");
  for (StringRef Name : ExtensionNames)
    if (Extensions.contains(Name))
      Builder.defineMacro("__bedrock_" + Name, "1");
}

bool BedrockTargetInfo::isValidFeatureName(StringRef Name) const {
  return llvm::is_contained(ExtensionNames, Name);
}

void BedrockTargetInfo::setFeatureEnabled(llvm::StringMap<bool> &Features,
                                          StringRef Name, bool Enabled) const {
  Features[Name] = Enabled;
  // VECTORFP depends on VECTOR.
  if (Name == "vectorfp" && Enabled)
    Features["vector"] = true;
  if (Name == "vector" && !Enabled)
    Features["vectorfp"] = false;
}

bool BedrockTargetInfo::handleTargetFeatures(std::vector<std::string> &Features,
                                             DiagnosticsEngine &Diags) {
  for (StringRef Feature : Features)
    if (Feature.consume_front("+"))
      Extensions.insert(Feature);
  return true;
}

bool BedrockTargetInfo::hasFeature(StringRef Feature) const {
  return Feature == "bedrock" || Extensions.contains(Feature);
}

std::optional<std::pair<unsigned, unsigned>>
BedrockTargetInfo::getVScaleRange(const LangOptions &LangOpts,
                                  ArmStreamingKind Mode,
                                  llvm::StringMap<bool> *FeatureMap) const {
  if (LangOpts.VScaleMin || LangOpts.VScaleMax)
    return std::pair(std::max(LangOpts.VScaleMin, 1u),
                     LangOpts.VScaleMax ? LangOpts.VScaleMax : 16u);
  bool HasVector =
      FeatureMap ? FeatureMap->lookup("vector") : hasFeature("vector");
  if (HasVector)
    return std::pair(1u, 16u);
  return std::nullopt;
}

bool BedrockTargetInfo::validateAsmConstraint(
    const char *&Name, TargetInfo::ConstraintInfo &Info) const {
  switch (*Name) {
  default:
    return false;
  case 'r':
  case 'f':
    Info.setAllowsRegister();
    return true;
  case 'm':
    Info.setAllowsMemory();
    return true;
  }
}
