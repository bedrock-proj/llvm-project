//===-- BedrockForms.h - Bedrock instruction and EA forms -------*- C++ -*-===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//
//
// The encodings of the Bedrock instruction set. BedrockGenForms.def is generated
// from the ISA specification and is the only place that holds encoding bits.
// Everything else names a form and gives values for its fields.
//
//===----------------------------------------------------------------------===//

#ifndef LLVM_BINARYFORMAT_BEDROCKFORMS_H
#define LLVM_BINARYFORMAT_BEDROCKFORMS_H

#include "llvm/ADT/ArrayRef.h"
#include "llvm/ADT/SmallVector.h"
#include "llvm/ADT/StringRef.h"
#include "llvm/Support/ErrorHandling.h"
#include <cassert>
#include <cstdint>
#include <optional>

namespace llvm::BedrockISA {

enum class Form : uint16_t {
#define BEDROCK_FORM(NAME, PATTERN) NAME,
#include "llvm/BinaryFormat/BedrockGenForms.def"
};

enum class EAForm : uint8_t {
#define BEDROCK_EA_FORM(NAME, COMPACT, DESCRIPTOR, SEGMENT, BASE, INDEX,       \
                        UPDATE)                                                \
  NAME,
#include "llvm/BinaryFormat/BedrockGenForms.def"
};

/// The register that an EA changes, and how.
enum class EAUpdate : uint8_t {
  None,
  IncrementBase,
  DecrementBase,
  IncrementIndex,
  DecrementIndex,
};

struct EAFormBits {
  EAForm Form;
  StringLiteral Compact;
  StringLiteral Descriptor;
  /// The field of the segment register, or 0 if the form has none.
  char Segment;
  /// The field of the base register, '0' for none, 'S' for SP or 'P' for PC.
  char Base;
  /// The field of the index register, or 0 if the form has none.
  char Index;
  EAUpdate Update;

  bool hasDisplacement() const { return Compact.back() == 'd'; }
};

inline constexpr EAFormBits EAForms[] = {
#define BEDROCK_EA_FORM(NAME, COMPACT, DESCRIPTOR, SEGMENT, BASE, INDEX,       \
                        UPDATE)                                                \
  {EAForm::NAME, COMPACT, DESCRIPTOR, SEGMENT, BASE, INDEX, EAUpdate::UPDATE},
#include "llvm/BinaryFormat/BedrockGenForms.def"
};

/// The bits of a form, most significant first. A letter names a field.
constexpr StringLiteral getPattern(Form F) {
  constexpr StringLiteral Patterns[] = {
#define BEDROCK_FORM(NAME, PATTERN) PATTERN,
#include "llvm/BinaryFormat/BedrockGenForms.def"
  };
  return Patterns[static_cast<unsigned>(F)];
}

struct FieldValue {
  char Field;
  uint64_t Value;
};

/// Put field values into a pattern. Every field of the pattern needs a value.
inline uint64_t applyFields(StringRef Pattern, ArrayRef<FieldValue> Fields) {
  uint64_t Bits = 0;
  for (size_t I = 0; I != Pattern.size(); ++I) {
    char C = Pattern[I];
    uint64_t Bit = C == '1';
    if (C != '0' && C != '1') {
      const FieldValue *Found = nullptr;
      for (const FieldValue &Field : Fields)
        if (Field.Field == C)
          Found = &Field;
      if (!Found)
        report_fatal_error("no value for a field of a Bedrock form");
      Bit = (Found->Value >> Pattern.drop_front(I + 1).count(C)) & 1;
    }
    Bits = (Bits << 1) | Bit;
  }
  return Bits;
}

inline bool matchesPattern(StringRef Pattern, uint64_t Bits) {
  for (size_t I = 0; I != Pattern.size(); ++I) {
    char Bit = (Bits >> (Pattern.size() - I - 1)) & 1 ? '1' : '0';
    if ((Pattern[I] == '0' || Pattern[I] == '1') && Pattern[I] != Bit)
      return false;
  }
  return true;
}

inline uint64_t extractField(StringRef Pattern, uint64_t Bits, char Field) {
  uint64_t Value = 0;
  for (size_t I = 0; I != Pattern.size(); ++I)
    if (Pattern[I] == Field)
      Value = (Value << 1) | ((Bits >> (Pattern.size() - I - 1)) & 1);
  return Value;
}

constexpr unsigned MaxInstructionBytes = 17;

/// The number of bytes that the opcode of a pattern takes, with the length bits.
constexpr unsigned getOpcodeBytes(StringRef Pattern) {
  switch (Pattern.size()) {
  case 7:
    return 1;
  case 10:
  case 14:
    return 2;
  case 18:
    return 3;
  case 26:
    return 4;
  case 34:
    return 5;
  case 42:
    return 6;
  }
  llvm_unreachable("no Bedrock opcode space has this width");
}

constexpr unsigned getOpcodeBytes(Form F) {
  return getOpcodeBytes(getPattern(F));
}

/// If the opcode of a pattern holds the length of the instruction.
constexpr bool isExtended(StringRef Pattern) { return Pattern.size() % 8 == 2; }

/// Write an opcode and its payload. The length bits come from the payload size.
inline bool encodeOpcode(StringRef Pattern, uint64_t Bits,
                         ArrayRef<uint8_t> Payload,
                         SmallVectorImpl<uint8_t> &Bytes) {
  unsigned OpcodeBytes = getOpcodeBytes(Pattern);
  if (!isExtended(Pattern)) {
    if (!Payload.empty())
      return false;
    if (OpcodeBytes == 2)
      Bytes.push_back(0x80 | (Bits >> 8));
    Bytes.push_back(Bits & 0xff);
    return true;
  }
  unsigned Total = OpcodeBytes + Payload.size();
  if (Total > MaxInstructionBytes)
    return false;
  unsigned Shift = (OpcodeBytes - 1) * 8;
  Bytes.push_back(0xc0 | ((Total - 3) << 2) | (Bits >> Shift));
  while (Shift) {
    Shift -= 8;
    Bytes.push_back((Bits >> Shift) & 0xff);
  }
  Bytes.append(Payload.begin(), Payload.end());
  return true;
}

inline SmallVector<uint8_t, 17> encodeForm(Form F, ArrayRef<FieldValue> Fields,
                                           ArrayRef<uint8_t> Payload = {}) {
  SmallVector<uint8_t, 17> Bytes;
  StringRef Pattern = getPattern(F);
  if (!encodeOpcode(Pattern, applyFields(Pattern, Fields), Payload, Bytes))
    report_fatal_error("a Bedrock instruction does not fit");
  return Bytes;
}

/// The bits of the opcode at the start of Bytes, if it has the width of F and
/// matches F.
inline std::optional<uint64_t> matchForm(Form F, ArrayRef<uint8_t> Bytes) {
  StringRef Pattern = getPattern(F);
  unsigned OpcodeBytes = getOpcodeBytes(Pattern);
  if (Bytes.size() < OpcodeBytes)
    return std::nullopt;
  unsigned Head = Bytes[0] < 0x80 ? 1 : Bytes[0] < 0xc0 ? 2 : 3;
  if (Head != (isExtended(Pattern) ? 3 : OpcodeBytes))
    return std::nullopt;
  uint64_t Bits = Bytes[0] & (Head == 1 ? 0x7f : Head == 2 ? 0x3f : 0x03);
  for (unsigned I = 1; I != OpcodeBytes; ++I)
    Bits = (Bits << 8) | Bytes[I];
  if (!matchesPattern(Pattern, Bits))
    return std::nullopt;
  return Bits;
}

/// The width of the d field of an EA form gives the sizes that it selects: two
/// bits select 1, 2, 4 or 8 bytes, and one bit selects 4 or 8.
inline unsigned getEAPayloadBytes(StringRef Compact, unsigned CompactBits) {
  size_t Width = Compact.count('d');
  if (Width == 0)
    return 0;
  return (Width == 1 ? 4u : 1u) << extractField(Compact, CompactBits, 'd');
}

/// The sizes of what follows an EA field. All forms that share a compact
/// pattern have a descriptor of the same size.
inline bool getEALayout(unsigned CompactBits, unsigned &DescriptorBytes,
                        unsigned &PayloadBytes) {
  for (const EAFormBits &F : EAForms) {
    if (!matchesPattern(F.Compact, CompactBits))
      continue;
    DescriptorBytes = F.Descriptor.size() / 8;
    PayloadBytes = getEAPayloadBytes(F.Compact, CompactBits);
    return true;
  }
  return false;
}

/// Write an EA: the value of its field in the opcode, and its descriptor.
inline uint8_t encodeEA(EAForm F, ArrayRef<FieldValue> Fields,
                        SmallVectorImpl<uint8_t> &Descriptor) {
  const EAFormBits &Bits = EAForms[static_cast<unsigned>(F)];
  if (!Bits.Descriptor.empty()) {
    uint64_t Value = applyFields(Bits.Descriptor, Fields);
    for (unsigned Shift = Bits.Descriptor.size(); Shift; Shift -= 8)
      Descriptor.push_back((Value >> (Shift - 8)) & 0xff);
  }
  return applyFields(Bits.Compact, Fields);
}

} // namespace llvm::BedrockISA

#endif // LLVM_BINARYFORMAT_BEDROCKFORMS_H
