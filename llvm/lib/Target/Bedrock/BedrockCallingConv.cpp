//===-- BedrockCallingConv.cpp - How the C ABI passes arguments -----------===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//

#include "BedrockCallingConv.h"
#include "llvm/IR/DerivedTypes.h"
#include <utility>

using namespace llvm;

#define BEDROCK_C_ARGUMENT_REGISTER(CLASS, INDEX, REG) CLASS(REG)
#define GENERAL(REG)
#define FLOATING(REG)
#define VECTOR(REG)
#define PREDICATE(REG)
#undef GENERAL
#define GENERAL(REG) Bedrock::REG,
static constexpr MCPhysReg GeneralRegisters[] = {
#include "llvm/TargetParser/BedrockGenCABI.inc"
};
#undef GENERAL
#define GENERAL(REG)
#undef FLOATING
#define FLOATING(REG) Bedrock::REG,
static constexpr MCPhysReg FloatingRegisters[] = {
#include "llvm/TargetParser/BedrockGenCABI.inc"
};
#undef FLOATING
#define FLOATING(REG)
#undef VECTOR
#define VECTOR(REG) Bedrock::REG,
static constexpr MCPhysReg VectorRegisters[] = {
#include "llvm/TargetParser/BedrockGenCABI.inc"
};
#undef VECTOR
#define VECTOR(REG)
#undef PREDICATE
#define PREDICATE(REG) Bedrock::REG,
static constexpr MCPhysReg PredicateRegisters[] = {
#include "llvm/TargetParser/BedrockGenCABI.inc"
};
#undef PREDICATE
#define PREDICATE(REG)
#undef BEDROCK_C_ARGUMENT_REGISTER
#undef GENERAL
#undef FLOATING
#undef VECTOR
#undef PREDICATE

/// The registers that a floating-point argument takes: one for a scalar, two for
/// a complex value, and one for each value of a structure of one to four
/// values. A complex value is a structure of two equal types, or two values that
/// the front end marks with inreg. The front end gives the structure as an array.
static unsigned getFloatParts(Type *Ty, ISD::ArgFlagsTy Flags) {
  if (Flags.isInReg())
    return 2;
  if (auto *Array = dyn_cast_or_null<ArrayType>(Ty))
    return Array->getNumElements() <= 4 ? Array->getNumElements() : 1;
  auto *Struct = dyn_cast_or_null<StructType>(Ty);
  return Struct && Struct->getNumElements() == 2 &&
                 Struct->getElementType(0) == Struct->getElementType(1)
             ? 2
             : 1;
}

bool llvm::isVectorTuple(const Type *Ty) {
  auto *Struct = dyn_cast<StructType>(Ty);
  return Struct && Struct->getNumElements() >= 2 &&
         Struct->getNumElements() <= 4 && all_equal(Struct->elements()) &&
         isa<ScalableVectorType>(Struct->getElementType(0)) &&
         !Struct->getElementType(0)->getScalarType()->isIntegerTy(1);
}

bool llvm::CC_Bedrock(unsigned ValNo, MVT ValVT, MVT LocVT,
                      CCValAssign::LocInfo LocInfo, ISD::ArgFlagsTy Flags,
                      Type *OrigTy, CCState &State) {
  auto &S = static_cast<BedrockCCState &>(State);
  bool IsFloat = ValVT.isFloatingPoint();
  auto InRegister = [&](unsigned ValNo, MCPhysReg Reg) {
    if (IsFloat)
      return CCValAssign::getReg(ValNo, ValVT, Reg, ValVT, CCValAssign::Full);
    CCValAssign::LocInfo Info = ValVT == MVT::i64 ? CCValAssign::Full
                                : Flags.isSExt()  ? CCValAssign::SExt
                                : Flags.isZExt()  ? CCValAssign::ZExt
                                                  : CCValAssign::AExt;
    return CCValAssign::getReg(ValNo, ValVT, Reg, MVT::i64, Info);
  };
  auto OnStack = [&](unsigned ValNo, int64_t Offset) {
    return CCValAssign::getMem(ValNo, ValVT, Offset, ValVT, CCValAssign::Full);
  };

  if (!S.RemainingParts.empty()) {
    CCValAssign Part = S.RemainingParts.pop_back_val();
    assert(Part.getValNo() == ValNo && Part.getValVT() == ValVT &&
           "the parts of an argument differ");
    S.addLoc(Part);
    return false;
  }
  if (ValVT.isScalableVector()) {
    bool IsPredicate = ValVT.getVectorElementType() == MVT::i1;
    ArrayRef<MCPhysReg> Registers = IsPredicate ? ArrayRef(PredicateRegisters)
                                                : ArrayRef(VectorRegisters);
    unsigned &Used =
        IsPredicate ? S.UsedPredicateRegisters : S.UsedVectorRegisters;
    // The last vector of a tuple gives all of them their places.
    ++S.PendingVectors;
    if (Flags.isInConsecutiveRegs() && !Flags.isInConsecutiveRegsLast())
      return false;
    unsigned Parts = std::exchange(S.PendingVectors, 0);
    unsigned FirstValNo = ValNo + 1 - Parts;
    // The first register of a tuple has an even number, as that of an
    // instruction has.
    unsigned First = Parts == 1 ? Used : alignTo(Used, 2);
    if (!Flags.isVarArg() && First + Parts <= Registers.size()) {
      Used = First + Parts;
      for (unsigned I = 0; I != Parts; ++I) {
        MCPhysReg Reg = Registers[First + I];
        S.AllocateReg(Reg);
        S.addLoc(CCValAssign::getReg(FirstValNo + I, ValVT, Reg, ValVT,
                                     CCValAssign::Full));
      }
      return false;
    }
    if (!Flags.isVarArg())
      Used = Registers.size();
    // The address of a copy is a general argument. The copy has every vector of a
    // tuple, and the others have the location of the address too.
    auto AddAddress = [&](MCPhysReg Reg, int64_t Offset) {
      for (unsigned I = 0; I != Parts; ++I)
        S.addLoc(Reg ? CCValAssign::getReg(FirstValNo + I, ValVT, Reg, MVT::i64,
                                           CCValAssign::Indirect)
                     : CCValAssign::getMem(FirstValNo + I, ValVT, Offset,
                                           MVT::i64, CCValAssign::Indirect));
    };
    if (!Flags.isVarArg() &&
        S.UsedGeneralRegisters < std::size(GeneralRegisters)) {
      MCPhysReg Reg = GeneralRegisters[S.UsedGeneralRegisters++];
      S.AllocateReg(Reg);
      AddAddress(Reg, 0);
      return false;
    }
    int64_t Offset = S.AllocateStack(BedrockCABI::ArgumentSlot,
                                     Align(BedrockCABI::ArgumentSlot));
    AddAddress(MCPhysReg(), Offset);
    return false;
  }
  if (ValVT != MVT::i32 && ValVT != MVT::i64 && ValVT != MVT::f32 &&
      ValVT != MVT::f64)
    return true;

  // Each class of registers has a cursor of its own.
  ArrayRef<MCPhysReg> Registers =
      IsFloat ? ArrayRef(FloatingRegisters) : ArrayRef(GeneralRegisters);
  unsigned &Used = IsFloat ? S.UsedFloatingRegisters : S.UsedGeneralRegisters;
  bool IsInt128 = OrigTy && OrigTy->isIntegerTy(128);
  unsigned Parts = IsFloat ? getFloatParts(OrigTy, Flags) : IsInt128 ? 2 : 1;

  // An unnamed argument is always on the stack, and leaves the registers to
  // others.
  if (!Flags.isVarArg()) {
    // The first register of an __int128 has an even number.
    unsigned First = IsInt128 ? alignTo(Used, 2) : Used;
    if (First + Parts <= Registers.size()) {
      Used = First + Parts;
      for (unsigned I = 0; I != Parts; ++I)
        S.AllocateReg(Registers[First + I]);
      S.addLoc(InRegister(ValNo, Registers[First]));
      for (unsigned I = Parts - 1; I != 0; --I)
        S.RemainingParts.push_back(InRegister(ValNo + I, Registers[First + I]));
      return false;
    }
    Used = Registers.size();
  }

  // The parts of a value are together in its slot. A half is in a register that
  // has the type of a float.
  bool IsHalf = OrigTy && OrigTy->isHalfTy();
  unsigned Bytes = IsHalf ? 2 : unsigned(ValVT.getStoreSize());
  int64_t Offset =
      S.AllocateStack(alignTo(Parts * Bytes, BedrockCABI::ArgumentSlot),
                      Align(BedrockCABI::ArgumentSlot));
  S.addLoc(OnStack(ValNo, Offset));
  for (unsigned I = Parts - 1; I != 0; --I)
    S.RemainingParts.push_back(OnStack(ValNo + I, Offset + I * Bytes));
  return false;
}
