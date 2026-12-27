//===-- BedrockMCEncoding.h - Bedrock MC encoding helpers -------*- C++ -*-===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//

#ifndef LLVM_LIB_TARGET_BEDROCK_MCTARGETDESC_BEDROCKMCENCODING_H
#define LLVM_LIB_TARGET_BEDROCK_MCTARGETDESC_BEDROCKMCENCODING_H

#include "llvm/ADT/ArrayRef.h"
#include "llvm/ADT/SmallString.h"
#include "llvm/ADT/SmallVector.h"
#include "llvm/ADT/StringRef.h"
#include "llvm/BinaryFormat/BedrockForms.h"
#include <cstdint>

namespace llvm {

class MCInst;
class MCRegisterInfo;

namespace BedrockMC {

/// Values of the segment selector field of an effective address. No value
/// selects CS.
enum SegmentSelector : uint8_t {
  SegmentDS = 0,
  SegmentSS = 1,
  SegmentXS = 2,
  SegmentGS0 = 3,
  SegmentGS1 = 4,
  SegmentGS2 = 5,
  SegmentGS3 = 6,
  SegmentGS4 = 7,
};

/// The segment of an address that names none.
constexpr SegmentSelector DefaultSegment = SegmentDS;
/// The segment that holds the thread-local storage of the current thread.
constexpr SegmentSelector ThreadSegment = SegmentGS0;

enum class ScalarOperandKind : uint8_t {
  None,
  GPR,
  EA,
  Immediate,
  TailSigned,
  Segment,
  FixedSP,
  FixedCS,
  FixedImmediate,
  MemoryOrder,
  RegisterSelector,
  /// A signed immediate after the opcode. The field gives its width.
  AutoImmediate
};

struct ScalarOperandDesc {
  ScalarOperandKind Kind;
  char Field;
  uint8_t Width;
  bool Signed;
  uint64_t FixedValue;
  uint64_t AllowedMask[4];

  bool allows(unsigned Value) const {
    return Value < 256 && (AllowedMask[Value / 64] & (uint64_t(1) << (Value % 64)));
  }
};

struct ScalarEncodingForm {
  const char *Id;
  const char *Mnemonic;
  const char *Pattern;
  /// A field of the pattern that has one value in this entry, or 0.
  uint8_t ConstantField;
  uint8_t ConstantValue;
  uint8_t FixedPayloadBytes;
  const char *Suffixes;
  uint8_t SuffixField;
  uint16_t AllowedSuffixMask;
  uint8_t ConditionField;
  uint16_t AllowedConditionMask;
  uint8_t OperandCount;
#define BEDROCK_SCALAR_OPERAND_FIELDS(N)                                    \
  uint8_t Operand##N##Kind;                                                 \
  uint8_t Operand##N##Field;                                                \
  uint8_t Operand##N##Width;                                                \
  bool Operand##N##Signed;                                                  \
  uint64_t Operand##N##FixedValue;                                          \
  uint64_t Operand##N##AllowedMask0;                                        \
  uint64_t Operand##N##AllowedMask1;                                        \
  uint64_t Operand##N##AllowedMask2;                                        \
  uint64_t Operand##N##AllowedMask3
  BEDROCK_SCALAR_OPERAND_FIELDS(0);
  BEDROCK_SCALAR_OPERAND_FIELDS(1);
  BEDROCK_SCALAR_OPERAND_FIELDS(2);
  BEDROCK_SCALAR_OPERAND_FIELDS(3);
#undef BEDROCK_SCALAR_OPERAND_FIELDS
  uint8_t DistinctOperandA;
  uint8_t DistinctOperandB;

  ScalarOperandDesc operand(unsigned Index) const;
  /// The operands in the order of their bytes after the opcode: EAs, then
  /// immediates, each with the field nearest the least significant bit first,
  /// then operands that have no field.
  SmallVector<unsigned, 4> payloadOrder() const;
  int distinctOperandA() const {
    return DistinctOperandA == UINT8_MAX ? -1 : DistinctOperandA;
  }
  int distinctOperandB() const {
    return DistinctOperandB == UINT8_MAX ? -1 : DistinctOperandB;
  }
};

struct RegisterSelector {
  uint8_t Group;
  const char *Name;
  uint64_t Encoding;
};

/// How the operands of an instruction fill the fields of a form.
struct FormInst {
  unsigned Opcode;
  BedrockISA::Form Form;
  const char *OperandFields;
  const char *ConstantField;
  uint8_t ConstantValue;
};

#define GET_BedrockFormInsts_DECL
#define GET_BedrockRegisterSelectors_DECL
#define GET_BedrockScalarEncodingForms_DECL
#include "BedrockGenSearchableTables.inc"

ArrayRef<ScalarEncodingForm> scalarEncodingForms();
bool isRegisterSelectorName(StringRef Name);
bool isReservedAssemblyName(StringRef Name);
bool lookupRegisterSelector(unsigned Group, StringRef Name,
                            uint64_t &Encoding);

enum class EABase : uint8_t { GPR, SP, PC, Zero, Abs };
enum class EAUpdate : uint8_t { None, PostInc, PreDec };

/// What the address of an EA form consists of. An update applies to the index
/// if there is one, and to the base otherwise.
struct EAShape {
  BedrockISA::EAForm Form;
  EABase Base;
  bool HasSegment;
  bool HasIndex;
  bool HasDisp;
  EAUpdate Update;
};

ArrayRef<EAShape> getEAShapes();

void createRawInst(ArrayRef<uint8_t> Bytes, MCInst &Inst);
bool getRawInstBytes(const MCInst &Inst, SmallVectorImpl<uint8_t> &Bytes);

/// Encode an instruction that BedrockFormInsts has. False for any other.
bool encodeFormInst(const MCInst &Inst, const MCRegisterInfo &MRI,
                    SmallVectorImpl<uint8_t> &Bytes);

bool decodeRawInst(ArrayRef<uint8_t> Bytes, uint64_t &Size,
                   SmallString<128> &Text);
bool getInstructionSize(ArrayRef<uint8_t> Bytes, uint64_t &Size);

} // namespace BedrockMC
} // namespace llvm

#endif
