//===- Bedrock.cpp --------------------------------------------------------===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//

#include "ABIInfoImpl.h"
#include "TargetInfo.h"
#include "clang/AST/Attr.h"
#include "clang/AST/RecordLayout.h"
#include "llvm/ADT/SmallPtrSet.h"

using namespace clang;
using namespace clang::CodeGen;

namespace {

namespace BedrockCABI {
#define BEDROCK_C_CALLING_CONVENTION(STACK_POINTER, GROWTH, ENTRY_ALIGNMENT,   \
                                     FIRST_ARGUMENT_OFFSET, ARGUMENT_SLOT,     \
                                     SRET_REGISTER, RED_ZONE)                  \
  static constexpr unsigned EntryAlignment = ENTRY_ALIGNMENT;                  \
  static constexpr unsigned ArgumentSlot = ARGUMENT_SLOT;
#include "llvm/TargetParser/BedrockGenCABI.inc"
#undef BEDROCK_C_CALLING_CONVENTION

#define GENERAL 0
#define FLOATING 1
#define VECTOR 0
#define PREDICATE 0
static constexpr unsigned FloatArguments = 0
#define BEDROCK_C_ARGUMENT_REGISTER(CLASS, INDEX, REG) +CLASS
#include "llvm/TargetParser/BedrockGenCABI.inc"
#undef BEDROCK_C_ARGUMENT_REGISTER
    ;
static constexpr unsigned FloatResults = 0
#define BEDROCK_C_RESULT_REGISTER(CLASS, INDEX, REG) +CLASS
#include "llvm/TargetParser/BedrockGenCABI.inc"
#undef BEDROCK_C_RESULT_REGISTER
    ;
#undef GENERAL
#undef FLOATING
#undef VECTOR
#undef PREDICATE
} // namespace BedrockCABI

class BedrockABIInfo : public DefaultABIInfo {
  static constexpr unsigned StackSlotSize = BedrockCABI::ArgumentSlot;
  static constexpr unsigned MaxAggregateAlign = BedrockCABI::EntryAlignment;
  static constexpr unsigned NumFloatArguments = BedrockCABI::FloatArguments;
  /// The most values of a structure that passes in floating-point registers.
  static constexpr unsigned MaxFloatAggregate = BedrockCABI::FloatResults;

public:
  BedrockABIInfo(CodeGenTypes &CGT) : DefaultABIInfo(CGT) {}

  /// FloatsLeft is the number of floating-point argument registers that the
  /// arguments so far have left.
  ABIArgInfo classifyArgumentType(QualType Ty, unsigned &FloatsLeft) const;
  ABIArgInfo classifyReturnType(QualType RetTy) const;

  void computeInfo(CGFunctionInfo &FI) const override {
    if (!getCXXABI().classifyReturnType(FI))
      FI.getReturnInfo() = classifyReturnType(FI.getReturnType());
    unsigned FloatsLeft = NumFloatArguments;
    for (auto [I, Arg] : llvm::enumerate(FI.arguments())) {
      // An unnamed argument takes no register.
      unsigned None = 0;
      bool IsNamed = I < FI.getNumRequiredArgs();
      Arg.info = classifyArgumentType(Arg.type, IsNamed ? FloatsLeft : None);
    }
  }

  bool isHomogeneousAggregateBaseType(QualType Ty) const override {
    const auto *BT = Ty->getAs<BuiltinType>();
    return BT && (BT->getKind() == BuiltinType::Float16 ||
                  BT->getKind() == BuiltinType::Float ||
                  BT->getKind() == BuiltinType::Double ||
                  BT->getKind() == BuiltinType::LongDouble);
  }
  bool isHomogeneousAggregateSmallEnough(const Type *Base,
                                         uint64_t Members) const override {
    return Members <= MaxFloatAggregate;
  }

  RValue EmitVAArg(CodeGenFunction &CGF, Address VAListAddr, QualType Ty,
                   AggValueSlot Slot) const override;

private:
  ABIArgInfo getByValAggregate(QualType Ty,
                               llvm::Type *Padding = nullptr) const;
  llvm::Type *getSmallAggregateCoerceType(QualType Ty) const;
  /// The number of values of a structure that passes in floating-point
  /// registers, with their type in Base, or 0 for any other type.
  unsigned getFloatAggregate(QualType Ty, const Type *&Base) const;
  llvm::Type *getFloatAggregateType(const Type *Base, unsigned Members) const;
};

class BedrockTargetCodeGenInfo : public TargetCodeGenInfo {
public:
  BedrockTargetCodeGenInfo(CodeGenTypes &CGT)
      : TargetCodeGenInfo(std::make_unique<BedrockABIInfo>(CGT)) {}

  void setTargetAttributes(const Decl *D, llvm::GlobalValue *GV,
                           CodeGenModule &CGM) const override;

  void checkFunctionABI(CodeGenModule &CGM,
                        const FunctionDecl *Decl) const override;
  void checkFunctionCallABI(CodeGenModule &CGM, SourceLocation CallLoc,
                            const FunctionDecl *Caller,
                            const FunctionDecl *Callee, const CallArgList &Args,
                            QualType ReturnType) const override;
};

} // namespace

enum class BedrockAggregateLayoutIssue {
  None,
  AlignasAbovePack,
  OverAligned,
  NonBaselineBitField,
  EmptyOrZeroLength,
};

static BedrockAggregateLayoutIssue getNonBaselineAggregateLayoutIssue(
    ASTContext &Context, QualType Ty,
    llvm::SmallPtrSetImpl<const RecordDecl *> &Visited) {
  Ty = Ty.getCanonicalType();
  if (const auto *ArrayTy = Context.getAsArrayType(Ty)) {
    if (const auto *CAT = dyn_cast<ConstantArrayType>(ArrayTy);
        CAT && CAT->getSize().isZero())
      return BedrockAggregateLayoutIssue::EmptyOrZeroLength;
    return getNonBaselineAggregateLayoutIssue(
        Context, ArrayTy->getElementType(), Visited);
  }

  const auto *RecordTy = Ty->getAs<RecordType>();
  if (!RecordTy)
    return BedrockAggregateLayoutIssue::None;
  const RecordDecl *Record = RecordTy->getDecl()->getDefinition();
  if (!Record || !Visited.insert(Record).second)
    return BedrockAggregateLayoutIssue::None;

  if (isEmptyRecord(Context, Ty, /*AllowArrays=*/true))
    return BedrockAggregateLayoutIssue::EmptyOrZeroLength;
  if (Context.getTypeAlign(Ty) > 128)
    return BedrockAggregateLayoutIssue::OverAligned;

  // The limit of #pragma pack in bits.
  const auto *Pack = Record->getAttr<MaxFieldAlignmentAttr>();
  for (const FieldDecl *Field : Record->fields()) {
    QualType FieldTy = Field->getType();
    if (Pack && Field->getMaxAlignment() > Pack->getAlignment())
      return BedrockAggregateLayoutIssue::AlignasAbovePack;

    if (Field->isBitField()) {
      QualType BaseTy = FieldTy.getCanonicalType().getUnqualifiedType();
      if (!BaseTy->isBooleanType() && BaseTy != Context.IntTy &&
          BaseTy != Context.UnsignedIntTy)
        return BedrockAggregateLayoutIssue::NonBaselineBitField;
    }

    BedrockAggregateLayoutIssue Nested = getNonBaselineAggregateLayoutIssue(
        Context, FieldTy, Visited);
    if (Nested != BedrockAggregateLayoutIssue::None)
      return Nested;
  }
  return BedrockAggregateLayoutIssue::None;
}

static bool containsNonBaselineEnum(
    ASTContext &Context, QualType Ty,
    llvm::SmallPtrSetImpl<const RecordDecl *> &Visited) {
  Ty = Ty.getCanonicalType().getUnqualifiedType();
  if (const auto *EnumTy = Ty->getAs<EnumType>()) {
    QualType IntegerTy = EnumTy->getDecl()->getIntegerType();
    return !IntegerTy.isNull() &&
           !Context.hasSameType(IntegerTy.getCanonicalType().getUnqualifiedType(),
                                Context.IntTy);
  }
  if (const auto *ArrayTy = Context.getAsArrayType(Ty))
    return containsNonBaselineEnum(Context, ArrayTy->getElementType(),
                                   Visited);
  if (const auto *AtomicTy = Ty->getAs<AtomicType>())
    return containsNonBaselineEnum(Context, AtomicTy->getValueType(), Visited);

  const auto *RecordTy = Ty->getAs<RecordType>();
  if (!RecordTy)
    return false;
  const RecordDecl *Record = RecordTy->getDecl()->getDefinition();
  if (!Record || !Visited.insert(Record).second)
    return false;
  return llvm::any_of(Record->fields(), [&](const FieldDecl *Field) {
    return containsNonBaselineEnum(Context, Field->getType(), Visited);
  });
}

enum class BedrockNonBaselineTypeKind {
  None,
  BitInt,
  FixedVector,
};

static BedrockNonBaselineTypeKind getNonBaselineExtendedType(
    ASTContext &Context, QualType Ty,
    llvm::SmallPtrSetImpl<const RecordDecl *> &Visited) {
  Ty = Ty.getCanonicalType().getUnqualifiedType();
  if (Ty->isBitIntType())
    return BedrockNonBaselineTypeKind::BitInt;
  if (Ty->isVectorType())
    return BedrockNonBaselineTypeKind::FixedVector;
  if (const auto *ArrayTy = Context.getAsArrayType(Ty))
    return getNonBaselineExtendedType(Context, ArrayTy->getElementType(),
                                      Visited);
  if (const auto *AtomicTy = Ty->getAs<AtomicType>())
    return getNonBaselineExtendedType(Context, AtomicTy->getValueType(),
                                      Visited);

  const auto *RecordTy = Ty->getAs<RecordType>();
  if (!RecordTy)
    return BedrockNonBaselineTypeKind::None;
  const RecordDecl *Record = RecordTy->getDecl()->getDefinition();
  if (!Record || !Visited.insert(Record).second)
    return BedrockNonBaselineTypeKind::None;
  for (const FieldDecl *Field : Record->fields()) {
    BedrockNonBaselineTypeKind Kind = getNonBaselineExtendedType(
        Context, Field->getType(), Visited);
    if (Kind != BedrockNonBaselineTypeKind::None)
      return Kind;
  }
  return BedrockNonBaselineTypeKind::None;
}

static void diagnoseNonBaselineTypes(CodeGenModule &CGM, SourceLocation Loc,
                                     ArrayRef<QualType> Types) {
  llvm::SmallPtrSet<const Type *, 4> Diagnosed;
  for (QualType Ty : Types) {
    if (!Diagnosed.insert(Ty.getCanonicalType().getTypePtr()).second)
      continue;

    llvm::SmallPtrSet<const RecordDecl *, 4> EnumVisited;
    if (containsNonBaselineEnum(CGM.getContext(), Ty, EnumVisited)) {
      std::string Description = Ty->isEnumeralType()
                                    ? "enum type with a non-int representation"
                                    : "type containing an enum with a non-int "
                                      "representation";
      CGM.Error(Loc, "Bedrock C ABI does not permit " + Description + " '" +
                         Ty.getAsString() +
                         "' across an external ABI boundary");
      continue;
    }

    llvm::SmallPtrSet<const RecordDecl *, 4> ExtensionVisited;
    BedrockNonBaselineTypeKind ExtensionKind = getNonBaselineExtendedType(
        CGM.getContext(), Ty, ExtensionVisited);
    if (ExtensionKind != BedrockNonBaselineTypeKind::None) {
      StringRef Description =
          ExtensionKind == BedrockNonBaselineTypeKind::BitInt
              ? "bit-precise integer type without an extension ABI"
              : "fixed-length vector type without an extension ABI";
      std::string Message = "Bedrock C ABI does not permit " +
                            Description.str() + " '" + Ty.getAsString() +
                            "' across an external ABI boundary";
      CGM.Error(Loc, Message);
      continue;
    }

    if (!Ty->isAggregateType())
      continue;

    llvm::SmallPtrSet<const RecordDecl *, 4> Visited;
    BedrockAggregateLayoutIssue Issue = getNonBaselineAggregateLayoutIssue(
        CGM.getContext(), Ty, Visited);
    if (Issue == BedrockAggregateLayoutIssue::None)
      continue;
    StringRef Description;
    switch (Issue) {
    case BedrockAggregateLayoutIssue::None:
      llvm_unreachable("non-baseline aggregate issue expected");
    case BedrockAggregateLayoutIssue::AlignasAbovePack:
      Description = "aggregate type with an _Alignas above its #pragma pack";
      break;
    case BedrockAggregateLayoutIssue::OverAligned:
      Description = "over-aligned aggregate type";
      break;
    case BedrockAggregateLayoutIssue::NonBaselineBitField:
      Description = "aggregate type with a non-baseline bit-field base type";
      break;
    case BedrockAggregateLayoutIssue::EmptyOrZeroLength:
      Description = "empty or zero-length aggregate type";
      break;
    }
    std::string Message = "Bedrock C ABI does not permit " +
                          Description.str() + " '" + Ty.getAsString() +
                          "' across an external ABI boundary";
    CGM.Error(Loc, Message);
  }
}

void BedrockTargetCodeGenInfo::setTargetAttributes(
    const Decl *D, llvm::GlobalValue *GV, CodeGenModule &CGM) const {
  const auto *VD = dyn_cast_or_null<VarDecl>(D);
  if (!VD || !VD->isExternallyVisible())
    return;
  diagnoseNonBaselineTypes(CGM, VD->getLocation(), {VD->getType()});
}

void BedrockTargetCodeGenInfo::checkFunctionABI(
    CodeGenModule &CGM, const FunctionDecl *Decl) const {
  if (!Decl->isExternallyVisible())
    return;
  SmallVector<QualType, 8> Types;
  Types.push_back(Decl->getReturnType());
  for (const ParmVarDecl *Param : Decl->parameters())
    Types.push_back(Param->getType());
  diagnoseNonBaselineTypes(CGM, Decl->getLocation(), Types);
}

void BedrockTargetCodeGenInfo::checkFunctionCallABI(CodeGenModule &CGM,
                                                    SourceLocation CallLoc,
                                                    const FunctionDecl *Caller,
                                                    const FunctionDecl *Callee,
                                                    const CallArgList &Args,
                                                    QualType ReturnType) const {
  if (Callee && !Callee->isExternallyVisible())
    return;
  SmallVector<QualType, 8> Types;
  Types.push_back(ReturnType);
  for (const CallArg &Arg : Args)
    Types.push_back(Arg.getType());
  diagnoseNonBaselineTypes(CGM, CallLoc, Types);
}

ABIArgInfo BedrockABIInfo::getByValAggregate(QualType Ty,
                                             llvm::Type *Padding) const {
  unsigned TypeAlign = getContext().getTypeAlign(Ty) / 8;
  return ABIArgInfo::getIndirect(CharUnits::fromQuantity(MaxAggregateAlign),
                                 getDataLayout().getAllocaAddrSpace(),
                                 /*ByVal=*/true,
                                 /*Realign=*/TypeAlign > MaxAggregateAlign,
                                 Padding);
}

llvm::Type *BedrockABIInfo::getSmallAggregateCoerceType(QualType Ty) const {
  uint64_t Bits = getContext().getTypeSize(Ty);
  if (Bits <= 64)
    return llvm::IntegerType::get(getVMContext(), llvm::alignTo(Bits, 8));

  llvm::Type *RegTy = llvm::Type::getInt64Ty(getVMContext());
  return llvm::ArrayType::get(RegTy, 2);
}

static bool containsUnion(ASTContext &Context, QualType Ty) {
  const auto *RD = Context.getBaseElementType(Ty)->getAsRecordDecl();
  if (!RD)
    return false;
  if (const auto *CXXRD = dyn_cast<CXXRecordDecl>(RD);
      CXXRD && llvm::any_of(CXXRD->bases(), [&](const CXXBaseSpecifier &Base) {
        return containsUnion(Context, Base.getType());
      }))
    return true;
  return RD->isUnion() || llvm::any_of(RD->fields(), [&](const FieldDecl *F) {
           return containsUnion(Context, F->getType());
         });
}

unsigned BedrockABIInfo::getFloatAggregate(QualType Ty,
                                           const Type *&Base) const {
  uint64_t Members = 0;
  if (!Ty->isRecordType() || !isHomogeneousAggregate(Ty, Base, Members) ||
      containsUnion(getContext(), Ty))
    return 0;
  return Members;
}

llvm::Type *BedrockABIInfo::getFloatAggregateType(const Type *Base,
                                                  unsigned Members) const {
  return llvm::ArrayType::get(CGT.ConvertType(QualType(Base, 0)), Members);
}

ABIArgInfo BedrockABIInfo::classifyArgumentType(QualType Ty,
                                                unsigned &FloatsLeft) const {
  // An argument that does not fit takes all the registers that are left.
  auto TakeFloats = [&](unsigned Count) {
    bool Fits = Count <= FloatsLeft;
    FloatsLeft = Fits ? FloatsLeft - Count : 0;
    return Fits;
  };

  // Keep the vectors of a tuple together, so that the back end sees the tuple.
  if (Ty->isBedrockSizelessBuiltinType())
    return ABIArgInfo::getDirect(CGT.ConvertType(Ty), /*Offset=*/0,
                                 /*Padding=*/nullptr,
                                 /*CanBeFlattened=*/false);

  // Complex scalars use two consecutive argument registers. Keeping the ABI
  // form direct lets Clang expose the real and imaginary components
  // independently to the backend rather than treating the value as an
  // aggregate copy.
  if (Ty->isAnyComplexType()) {
    ABIArgInfo Info = ABIArgInfo::getDirect(CGT.ConvertType(Ty), /*Offset=*/0,
                                            /*Padding=*/nullptr,
                                            /*CanBeFlattened=*/false);
    TakeFloats(2);
    // Preserve the pair grouping through IR argument legalization.
    Info.setInReg(true);
    return Info;
  }

  const RecordType *RT = Ty->getAsCanonical<RecordType>();
  if (RT) {
    CGCXXABI::RecordArgABI RAA = getRecordArgABI(RT, getCXXABI());
    if (RAA == CGCXXABI::RAA_Indirect)
      return getNaturalAlignIndirect(Ty, getDataLayout().getAllocaAddrSpace(),
                                     /*ByVal=*/false);
    if (RAA == CGCXXABI::RAA_DirectInMemory)
      return getByValAggregate(Ty);
  }

  if (isAggregateTypeForABI(Ty)) {
    if (isEmptyRecord(getContext(), Ty, /*AllowArrays=*/true))
      return ABIArgInfo::getIgnore();
    const Type *Base = nullptr;
    unsigned Members = getFloatAggregate(Ty, Base);
    if (!Members)
      return getByValAggregate(Ty);
    unsigned Unused = FloatsLeft;
    if (TakeFloats(Members))
      return ABIArgInfo::getDirect(getFloatAggregateType(Base, Members));
    // An argument without a value takes the registers that stay unused.
    return getByValAggregate(
        Ty, Unused ? getFloatAggregateType(Base, Unused) : nullptr);
  }

  if (const auto *ED = Ty->getAsEnumDecl())
    Ty = ED->getIntegerType();

  if (const auto *EIT = Ty->getAs<BitIntType>())
    if (EIT->getNumBits() > getContext().getTypeSize(getContext().Int128Ty))
      return getNaturalAlignIndirect(Ty, getDataLayout().getAllocaAddrSpace(),
                                     /*ByVal=*/true);

  if (Ty->isIntegralOrEnumerationType() && getContext().getTypeSize(Ty) <= 32)
    return ABIArgInfo::getExtend(Ty);

  if (isHomogeneousAggregateBaseType(Ty))
    TakeFloats(1);
  return ABIArgInfo::getDirect();
}

ABIArgInfo BedrockABIInfo::classifyReturnType(QualType RetTy) const {
  if (RetTy->isVoidType())
    return ABIArgInfo::getIgnore();

  if (RetTy->isAnyComplexType() || RetTy->isBedrockSizelessBuiltinType())
    return ABIArgInfo::getDirect(CGT.ConvertType(RetTy), /*Offset=*/0,
                                 /*Padding=*/nullptr,
                                 /*CanBeFlattened=*/false);

  if (isAggregateTypeForABI(RetTy)) {
    if (isEmptyRecord(getContext(), RetTy, /*AllowArrays=*/true))
      return ABIArgInfo::getIgnore();

    const Type *Base = nullptr;
    if (unsigned Members = getFloatAggregate(RetTy, Base))
      return ABIArgInfo::getDirect(getFloatAggregateType(Base, Members));

    if (getContext().getTypeSize(RetTy) <= 128)
      return ABIArgInfo::getDirect(getSmallAggregateCoerceType(RetTy));

    return ABIArgInfo::getIndirect(
        CharUnits::fromQuantity(MaxAggregateAlign),
        getDataLayout().getAllocaAddrSpace(), /*ByVal=*/false);
  }

  if (const auto *ED = RetTy->getAsEnumDecl())
    RetTy = ED->getIntegerType();

  if (const auto *EIT = RetTy->getAs<BitIntType>())
    if (EIT->getNumBits() > getContext().getTypeSize(getContext().Int128Ty))
      return getNaturalAlignIndirect(
          RetTy, getDataLayout().getAllocaAddrSpace(), /*ByVal=*/false);

  // A result has the same extension as an argument.
  if (RetTy->isIntegralOrEnumerationType() &&
      getContext().getTypeSize(RetTy) <= 32)
    return ABIArgInfo::getExtend(RetTy);

  return ABIArgInfo::getDirect();
}

RValue BedrockABIInfo::EmitVAArg(CodeGenFunction &CGF, Address VAListAddr,
                                 QualType Ty, AggValueSlot Slot) const {
  if (isEmptyRecord(getContext(), Ty, /*AllowArrays=*/true))
    return Slot.asRValue();

  // The slot of a scalable value has the address of a copy.
  if (Ty->isBedrockSizelessBuiltinType())
    return emitVoidPtrVAArg(CGF, VAListAddr, Ty, /*IsIndirect=*/true,
                            getContext().getTypeInfoInChars(Ty),
                            CharUnits::fromQuantity(StackSlotSize),
                            /*AllowHigherAlign=*/true, Slot);

  TypeInfoChars TInfo = getContext().getTypeInfoInChars(Ty);
  // The slot of a complex value holds the value.
  bool IsIndirect = isAggregateTypeForABI(Ty) && !Ty->isAnyComplexType();
  return emitVoidPtrVAArg(CGF, VAListAddr, Ty, IsIndirect, TInfo,
                          CharUnits::fromQuantity(StackSlotSize),
                          /*AllowHigherAlign=*/true, Slot);
}

std::unique_ptr<TargetCodeGenInfo>
CodeGen::createBedrockTargetCodeGenInfo(CodeGenModule &CGM) {
  return std::make_unique<BedrockTargetCodeGenInfo>(CGM.getTypes());
}
