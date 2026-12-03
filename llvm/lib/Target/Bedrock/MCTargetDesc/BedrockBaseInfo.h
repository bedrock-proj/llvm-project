//===-- BedrockBaseInfo.h - The generated encoding tables -------*- C++ -*-===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//
//
// The rows of the tables in Generated/BedrockGenTables.td, and what the code
// emitter, the disassembler, the instruction printer and the assembly parser
// read from them and from the TSFlags of the instructions.
//
//===----------------------------------------------------------------------===//

#ifndef LLVM_LIB_TARGET_BEDROCK_MCTARGETDESC_BEDROCKBASEINFO_H
#define LLVM_LIB_TARGET_BEDROCK_MCTARGETDESC_BEDROCKBASEINFO_H

#include "llvm/ADT/ArrayRef.h"
#include "llvm/ADT/SmallVector.h"
#include "llvm/ADT/StringRef.h"
#include "llvm/ADT/StringTable.h"
#include <cstdint>
#include <optional>
#include <string>

namespace llvm {
class MCInst;
class MCInstrDesc;
class MCRegisterInfo;

namespace Bedrock {

#define GET_BedrockEAFormKinds_DECL
#define GET_BedrockEAUpdates_DECL
#define GET_BedrockEAOperandKinds_DECL
#include "BedrockGenSearchableTables.inc"

struct BedrockOpcodeSpace {
  StringTable::Offset Name;
  uint8_t FramingBits;
  uint8_t FramingMask;
  uint8_t Framing;
  bool HasClass;
  uint8_t ClassBits;
  uint8_t ClassLo;
  uint8_t ClassHi;
  uint8_t HeaderBytes;
};

struct BedrockLengthField {
  uint8_t Lo;
  uint8_t Bits;
  uint8_t Base;
  uint8_t Invalid;
};

struct BedrockAllowedValue {
  uint16_t Set;
  uint64_t Start;
  uint64_t End;
};

struct BedrockOperandRelation {
  unsigned Inst;
  bool Sum;
  uint8_t First;
  uint8_t Second;
  uint8_t Limit;
};

struct BedrockEAEncoding {
  StringTable::Offset Profile;
  StringTable::Offset Form;
  uint8_t FormIndex;
  BedrockEAFormKinds Kind;
  uint8_t Bits;
  uint16_t Mask;
  uint16_t Value;
  uint8_t DescriptorBytes;
  uint8_t PayloadBits;
  bool PayloadSigned;
  uint8_t SegmentLo;
  uint8_t SegmentBits;
  unsigned SegmentClass;
  uint8_t BaseLo;
  uint8_t BaseBits;
  unsigned BaseClass;
  unsigned FixedBase;
  BedrockEAUpdates BaseUpdate;
  uint8_t IndexLo;
  uint8_t IndexBits;
  unsigned IndexClass;
  BedrockEAUpdates IndexUpdate;
};

struct BedrockEAOperandKind {
  uint8_t Index;
  StringTable::Offset Profile;
  uint64_t Forms;
  uint8_t Width;
  StringTable::Offset Scale;
};

// The sub-operands of an EA operand in an MCInst: the BedrockEAEncodings row
// of the selector, the row of the descriptor or -1, the segment, base and
// index registers, and the displacement, address or immediate.
enum EASubOperand : unsigned {
  EASelector,
  EADescriptor,
  EASegment,
  EABase,
  EAIndex,
  EAValue,
  EANumSubOperands,
};

ArrayRef<BedrockEAEncoding> eaEncodings();
const BedrockEAOperandKind &eaOperandKind(unsigned Kind);
StringRef profileOf(const BedrockEAEncoding &Encoding);
StringRef profileOf(const BedrockEAOperandKind &Kind);
StringRef formOf(const BedrockEAEncoding &Encoding);

// How a line writes the scale of an index for the kind: the interpretation
// width in bytes, or the name of the register group when the implementation
// gives the width (U-285).
std::string scaleOf(const BedrockEAOperandKind &Kind);

// Whether an EA operand of the kind takes the encoding: the encoding is of
// the operand's profile and of a form the operand does not exclude.
bool takesEncoding(const BedrockEAOperandKind &Kind,
                   const BedrockEAEncoding &Encoding);

// The opcode space of an instruction from its first two bytes.
const BedrockOpcodeSpace *findOpcodeSpace(uint8_t Byte0, uint8_t Byte1);
const BedrockLengthField &lengthField();

// Whether the set of BedrockAllowedValues that Set numbers holds the field or
// payload bits; set 0 holds every value.
bool allows(unsigned Set, uint64_t Bits);

// The first relation of the instruction that MI breaks (BedrockOperandRelation
// in BedrockClasses.td), or none.
const BedrockOperandRelation *brokenRelation(const MCInst &MI,
                                             const MCRegisterInfo &MRI);

// The encoding Bits of a floating-point format of FromBits bits converted to
// the format of ToBits bits as the Sail model converts an FEA immediate
// (fp_convert), when the conversion gives one value whatever FSTATUS holds: a
// finite value that the format holds without rounding, an infinity or a zero.
// A NaN, whose conversion FSTATUS.DN decides and which can raise NV, and a
// value that FSTATUS.RM rounds give none (U-284).
std::optional<uint64_t> convertFloat(uint64_t Bits, unsigned FromBits,
                                     unsigned ToBits);

// The size suffix name of the floating-point format of Bits bits (FP
// extension, size table HSD), and the bits of the format that a name, in any
// case, names (Assembler Source Grammar, Expressions and Literals).
char floatFormatName(unsigned Bits);
std::optional<unsigned> floatFormatBits(char Name);

// The encoded length that byte 0 gives in the opcode space, or none when the
// length field has its invalid value.
std::optional<unsigned> encodedLength(const BedrockOpcodeSpace &Space,
                                      uint8_t Byte0);

// The payload order that TSFlags holds (BedrockInst in BedrockClasses.td).
struct PayloadSlot {
  unsigned Operand;
  unsigned Bytes;
  bool Signed;
};
SmallVector<unsigned, 4> eaOperandIndices(uint64_t TSFlags);
SmallVector<PayloadSlot, 4> payloadSlots(uint64_t TSFlags);

// Whether the instruction's opcode space has a length field.
inline bool hasLengthField(uint64_t TSFlags) { return (TSFlags >> 52) & 1; }

// Whether an instruction with BodyFlags can be the body of an instruction with
// Flags (Repeated Scalar Execution chapter, Repeat Eligibility).
inline bool takesBody(uint64_t Flags, uint64_t BodyFlags) {
  switch ((Flags >> 55) & 3) {
  case 1:
    return (BodyFlags >> 53) & 1;
  case 2:
    return (BodyFlags >> 54) & 1;
  default:
    return false;
  }
}

// The index of the body operand of the instruction, if it has one.
std::optional<unsigned> bodyOperand(const MCInstrDesc &Desc);

// The bytes after the opcode space that the EA operand at OpNo selects.
unsigned eaBytes(const MCInst &MI, unsigned OpNo);

// The required length of the instruction: its opcode space and the payloads
// that it selects.
unsigned requiredLength(const MCInst &MI, const MCInstrDesc &Desc);

// The MCInst flags hold the encoded length that a LEN prefix requests, or 0.
inline unsigned requestedLength(unsigned Flags) { return Flags & 0xFF; }

} // namespace Bedrock
} // namespace llvm

#endif // LLVM_LIB_TARGET_BEDROCK_MCTARGETDESC_BEDROCKBASEINFO_H
