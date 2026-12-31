//===-- BedrockBaseInfo.h - What MC and CodeGen share -----------*- C++ -*-===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//
//
// The parts of an instruction as an MCInst or a MachineInstr holds them.
//
//===----------------------------------------------------------------------===//

#ifndef LLVM_LIB_TARGET_BEDROCK_MCTARGETDESC_BEDROCKBASEINFO_H
#define LLVM_LIB_TARGET_BEDROCK_MCTARGETDESC_BEDROCKBASEINFO_H

#include "llvm/ADT/APFloat.h"
#include "llvm/ADT/ArrayRef.h"
#include "llvm/ADT/SmallVector.h"
#include "llvm/ADT/StringRef.h"
#include "llvm/BinaryFormat/BedrockForms.h"
#include "llvm/MC/MCInstrDesc.h"
#include "llvm/Support/SMLoc.h"
#include <optional>

namespace llvm {

class MCContext;
class MCExpr;
class MCInst;
class MCInstrInfo;
class MCRegisterInfo;

namespace BedrockII {
/// The operands of an EA.
enum EAOperand : unsigned {
  EASegment,      ///< A segment register, or NoRegister for the default.
  EABase,         ///< A general register, SP, PC, or NoRegister for zero.
  EAIndex,        ///< A general register, or NoRegister.
  EAMode,         ///< An EAUpdate, and the size of the displacement.
  EADisplacement, ///< An immediate or an expression.
  NumEAOperands,
};

/// The mode of an EA. DisplacementBytes is the least size that the displacement
/// takes, or its size if it IsExact. With 0, a displacement of zero has no
/// payload.
inline unsigned makeEAMode(BedrockISA::EAUpdate Update,
                           unsigned DisplacementBytes = 0,
                           bool IsExact = false) {
  return static_cast<unsigned>(Update) | DisplacementBytes << 3 |
         unsigned(IsExact) << 7;
}
inline BedrockISA::EAUpdate getEAUpdate(unsigned Mode) {
  return static_cast<BedrockISA::EAUpdate>(Mode & 7);
}
inline unsigned getEADisplacementBytes(unsigned Mode) {
  return (Mode >> 3) & 15;
}
inline bool isEADisplacementExact(unsigned Mode) { return (Mode >> 7) & 1; }

/// The scales of an index that VLEN gives: the bytes of a vector and of a packed
/// predicate. VBYTES2 to VBYTES4 are the bytes of so many vectors. Any other
/// scale is a number of bytes.
enum VariableScale : unsigned {
  VBYTES = 1u << 30,
  VBYTES2,
  VBYTES3,
  VBYTES4,
  PBYTES
};
/// The vectors that a scale is the bytes of, or 0.
inline unsigned getScaleVectors(unsigned Scale) {
  return Scale >= VBYTES && Scale <= VBYTES4 ? Scale - VBYTES + 1 : 0;
}

/// The type of an EA operand gives the bytes of its access. The displacement of a
/// gather or a scatter is an operand of its own.
enum OperandType : unsigned {
  OPERAND_EA_1 = MCOI::OPERAND_FIRST_TARGET,
  OPERAND_EA_2,
  OPERAND_EA_4,
  OPERAND_EA_8,
  OPERAND_EA_16,
  OPERAND_EA_VBYTES,
  OPERAND_EA_VBYTES2,
  OPERAND_EA_VBYTES3,
  OPERAND_EA_VBYTES4,
  OPERAND_EA_PBYTES,
  OPERAND_ELEMENT_DISPLACEMENT,
};
/// The vectors that an access of this type is, or 0.
inline unsigned getAccessVectors(unsigned Type) {
  return Type >= OPERAND_EA_VBYTES && Type <= OPERAND_EA_VBYTES4
             ? Type - OPERAND_EA_VBYTES + 1
             : 0;
}
/// The access has a fixed size.
inline unsigned getAccessBytes(const MCInstrDesc &Desc, unsigned OpNo) {
  unsigned Type = Desc.operands()[OpNo].OperandType;
  assert(Type >= OPERAND_EA_1 && Type <= OPERAND_EA_16 && "VLEN gives the size");
  return 1 << (Type - OPERAND_EA_1);
}

/// No operand has this number in the fields of TSFlags.
constexpr unsigned NoOperand = 15;

/// The operand where the EA of the low (0) or high (1) field starts.
inline unsigned getEAOperand(const MCInstrDesc &Desc, unsigned High) {
  return (Desc.TSFlags >> (High ? 4 : 0)) & 15;
}

constexpr unsigned MaxPayloads = 2;

inline unsigned getPayloadOperand(const MCInstrDesc &Desc, unsigned Payload) {
  return (Desc.TSFlags >> (8 + 8 * Payload)) & 15;
}
inline unsigned getPayloadBytes(const MCInstrDesc &Desc, unsigned Payload) {
  return (Desc.TSFlags >> (12 + 8 * Payload)) & 15;
}

/// The size of the payload that holds an operand, or 0 if none does.
inline unsigned getOperandPayloadBytes(const MCInstrDesc &Desc, unsigned OpNo) {
  for (unsigned I = 0; I != MaxPayloads; ++I)
    if (getPayloadOperand(Desc, I) == OpNo)
      return getPayloadBytes(Desc, I);
  return 0;
}

/// The flags of an MCInst: the length that LEN gives, or 0, and if the size of
/// the payload of a relative target is in the text, which keeps it as it is.
constexpr unsigned LengthMask = 31;
constexpr unsigned ExactTarget = 32;

/// The repeats that an instruction can be the body of.
enum class RepeatBody { None, REP, REPcc };
inline RepeatBody getRepeatBody(const MCInstrDesc &Desc) {
  return static_cast<RepeatBody>((Desc.TSFlags >> 24) & 3);
}

/// If the header of the instruction holds its length, so that a payload or
/// padding can follow it.
inline bool isExtended(const MCInstrDesc &Desc) {
  return (Desc.TSFlags >> 28) & 1;
}

/// The bit of the program properties that stands for the extension of the
/// instruction, or 0 for the base ISA.
inline unsigned getExtensionBit(const MCInstrDesc &Desc) {
  unsigned Extension = (Desc.TSFlags >> 29) & 7;
  return Extension ? 1 << (Extension - 1) : 0;
}

/// The number of low bits that can be nonzero in a register that the
/// instruction writes, as its size gives it.
inline unsigned getResultBits(const MCInstrDesc &Desc) {
  unsigned Size = (Desc.TSFlags >> 26) & 3;
  return Size ? 4 << Size : 64;
}

/// Where a relocation can write its field.
enum RelocationPlace : unsigned {
  Data = 1 << 0,
  Immediate = 1 << 1,
  /// The displacement of an EA with PC as its base, without and with an index.
  PCDisplacement = 1 << 2,
  PCIndexDisplacement = 1 << 10,
  /// The displacement of an EA with SP as its base, or of a gather or scatter.
  PlainDisplacement = 1 << 3,
  /// The displacement of an EA with only a general register.
  GPRDisplacement = 1 << 4,
  /// The displacement of an EA with a segment or an index.
  SegmentDisplacement = 1 << 5,
  /// An absolute address.
  Address = 1 << 6,
  /// The target of JMP, of another branch, and of a call.
  Jump = 1 << 7,
  Branch = 1 << 8,
  Call = 1 << 9,

  AnyPCDisplacement = PCDisplacement | PCIndexDisplacement,
  AnyDisplacement = PlainDisplacement | GPRDisplacement | SegmentDisplacement,
  /// An offset that the instruction adds to a base.
  BaseRelative = Immediate | GPRDisplacement | SegmentDisplacement,
};

/// A relocation that source can select. A symbol reference has its type as the
/// specifier of an MC expression, and as the target flag of a machine operand.
/// The type R_BEDROCK_NONE lets the operand choose.
struct SelectableRelocation {
  unsigned Type;
  /// What the source writes after @.
  StringLiteral Notation;
  /// The width of the field.
  unsigned Bits;
  /// The places that the ELF ABI allows, of RelocationPlace.
  unsigned Places;
};

ArrayRef<SelectableRelocation> getSelectableRelocations();

/// If the relocation writes a field of so many bits at the place.
bool canRelocate(unsigned Type, RelocationPlace Place, unsigned Bits);

/// The width of the field of a specifier, or 0 if the operand chooses.
unsigned getSpecifierBits(unsigned Specifier);

} // namespace BedrockII

namespace BedrockMC {

/// Condition numbers, as the instructions hold them.
enum CondCode : unsigned {
  COND_T,
  COND_F,
  COND_EQ,
  COND_NE,
  COND_ULT,
  COND_UGE,
  COND_MI,
  COND_PL,
  COND_VS,
  COND_VC,
  COND_ULE,
  COND_UGT,
  COND_LT,
  COND_GE,
  COND_LE,
  COND_GT,
};

StringRef getCondName(unsigned Cond);
std::optional<unsigned> parseCondName(StringRef Name);

/// A floating-point condition has a bit for each relation: unordered, less,
/// equal and greater, from the highest.
StringRef getFloatCondName(unsigned Cond);
std::optional<unsigned> parseFloatCondName(StringRef Name);

StringRef getOrderName(unsigned Order);
std::optional<unsigned> parseOrderName(StringRef Name);

/// The number of a pair of general registers, from PAIRn.
std::optional<unsigned> parseGPRPairName(StringRef Name);
/// The number of a pair of floating-point registers, from FPAIRn.
std::optional<unsigned> parseFPRPairName(StringRef Name);
/// The number of a pair of vector registers, from VPAIRn.
/// The number of a pair of predicate registers, from PPAIRn.
std::optional<unsigned> parsePRPairName(StringRef Name);

/// The format of a floating-point value of 16, 32 or 64 bits.
const fltSemantics &getFloatFormat(unsigned Bits);

/// The value of a wider format that an instruction makes of a floating-point
/// immediate. A NaN keeps its sign, its payload, and if it is signaling.
uint64_t widenFloat(uint64_t Value, unsigned FromBits, unsigned ToBits);

/// The value that widenFloat makes Value of, if there is one.
std::optional<uint64_t> narrowFloat(uint64_t Value, unsigned FromBits,
                                    unsigned ToBits);

/// If the assembler reads Name as something other than a symbol.
bool isReservedName(StringRef Name);

/// The specifier of a symbol reference in an expression.
unsigned getSpecifier(const MCExpr *Expr);

/// Report that a relocation cannot write the field where the source has it.
void reportMisplaced(MCContext &Ctx, SMLoc Loc, unsigned Type);

struct EncodedEA {
  /// The field in the opcode.
  uint8_t Field = 0;
  SmallVector<uint8_t, 2> Descriptor;
  unsigned DisplacementBytes = 0;
};

/// The shortest encoding of the EA that starts at operand OpNo, if there is one.
std::optional<EncodedEA> encodeEA(const MCInst &MI, unsigned OpNo,
                                  const MCRegisterInfo &MRI);

/// The bytes that the encoding needs, without the padding that LEN asks for.
unsigned getRequiredBytes(const MCInst &MI, const MCInstrInfo &MCII,
                          const MCRegisterInfo &MRI);

/// The shortest payload that the forms with the syntax of an instruction have.
unsigned getLeastPayloadBytes(unsigned Opcode, const MCInstrInfo &MCII);

/// An instruction with a relative target has forms for more than one width.
struct RelativeForm {
  unsigned Opcode;
  /// The bits of the target.
  unsigned Bits;
};

/// All widths of a relative instruction, narrowest first, or nothing if the
/// instruction has no relative target. The target is the last operand.
ArrayRef<RelativeForm> getRelativeForms(unsigned Opcode);

/// Gives the instruction the opcode of another of its relative forms, which is
/// not a narrower one.
void setRelativeForm(MCInst &Inst, unsigned Opcode);

/// Give a relative instruction to a symbol the narrowest field that the
/// specifier of the symbol allows. The assembler widens it when it has to. A
/// number takes the narrowest field that holds it, but an extended form stays
/// one: the parser took the shortest that the text allows.
void takeNarrowestTarget(MCInst &Inst, const MCInstrInfo &MCII);

/// The operands of REPcc.
enum RepeatOperand : unsigned { RepeatCond, RepeatCounter, RepeatedBody };

/// If a repeat with the condition Cond can have Body as its body.
bool isRepeatBody(const MCInst &Body, unsigned Cond, const MCInstrInfo &MCII);

} // namespace BedrockMC
} // namespace llvm

#endif // LLVM_LIB_TARGET_BEDROCK_MCTARGETDESC_BEDROCKBASEINFO_H
