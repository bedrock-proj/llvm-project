//===-- BedrockVectorEmitter.cpp - Generate <bedrockvectorintrin.h> -------===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//
//
// These backends read bedrock_vector.td, and emit the header of the vector
// functions of Bedrock, their builtins, and what Sema and CodeGen need for them.
//
//===----------------------------------------------------------------------===//

#include "TableGenBackends.h"
#include "llvm/ADT/SmallVector.h"
#include "llvm/ADT/StringExtras.h"
#include "llvm/TableGen/Error.h"
#include "llvm/TableGen/Record.h"
#include "llvm/TableGen/StringToOffsetTable.h"
#include "llvm/TableGen/TableGenBackend.h"

using namespace llvm;

namespace {

/// The type of an element, by the end of the name of a function.
struct ElementType {
  char Class = 0; // s, u, f or b
  unsigned Bits = 0;

  ElementType() = default;
  ElementType(StringRef Name) : Class(Name[0]) {
    if (Name.drop_front().getAsInteger(10, Bits) || Bits < 8 || Bits > 64 ||
        !isPowerOf2_32(Bits) || !StringRef("sufb").contains(Class))
      PrintFatalError("invalid element type '" + Name + "'");
  }

  ElementType as(char Other) const {
    ElementType T = *this;
    T.Class = Other;
    return T;
  }

  std::string getVectorName(unsigned Count = 1) const {
    StringRef Name = Class == 's' ? "int" : Class == 'u' ? "uint" : "float";
    return ("__bedrock_v" + Name + Twine(Bits) +
            (Count == 1 ? "" : "x" + Twine(Count)) + "_t")
        .str();
  }
  std::string getName() const {
    if (Class == 'f')
      return Bits == 16 ? "_Float16" : Bits == 32 ? "float" : "double";
    return ((Class == 'u' ? "uint" : "int") + Twine(Bits) + "_t").str();
  }
  /// The type in the prototype of a builtin.
  std::string getCode() const {
    if (Class == 'f')
      return Bits == 16 ? "x" : Bits == 32 ? "f" : "d";
    StringRef Size = Bits == 8    ? "c"
                     : Bits == 16 ? "s"
                     : Bits == 32 ? "i"
                                  : "Wi";
    return ((Class == 'u' ? "U" : "S") + Size).str();
  }
  std::string getVectorCode() const {
    return "q" + utostr(128 / Bits) + getCode();
  }
};

/// A type of a prototype: the name in the header and the code of the builtin.
struct Parameter {
  std::string Name;
  std::string Code;
  bool IsConstant = false;
};

struct VectorFunction {
  const Record *R;
  std::string Name;
  /// The element types of the result and of the source.
  ElementType Element, Source;
  /// The first is the result.
  SmallVector<Parameter, 6> Types;

  std::string getBuiltin() const { return "__builtin_bedrock_" + Name; }
  ArrayRef<Parameter> arguments() const {
    return ArrayRef(Types).drop_front();
  }
  bool hasConstant() const {
    return any_of(arguments(), [](const Parameter &P) { return P.IsConstant; });
  }
};

} // namespace

static void addType(const VectorFunction &F, StringRef Token, unsigned Count,
                    SmallVectorImpl<Parameter> &Types) {
  auto AddVector = [&](ElementType T) {
    Types.push_back({T.getVectorName(), T.getVectorCode()});
  };
  if (Token == "V")
    return AddVector(F.Element);
  if (Token == "VxN") {
    for (unsigned I = 0; I != Count; ++I)
      AddVector(F.Element);
    return;
  }
  if (Token == "W")
    return AddVector(F.Source);
  if (Token == "U")
    return AddVector(F.Element.as('u'));
  if (Token == "S")
    return AddVector(F.Element.as('s'));
  Parameter P;
  if (Token == "T")
    P = {F.Element.getVectorName(Count),
         "Qv" + utostr(Count) + F.Element.getVectorCode()};
  else if (Token == "P")
    P = {"__bedrock_predicate_t", "q16b"};
  else if (Token == "PP")
    P = {"__bedrock_predicate_t *", "q16b*"};
  else if (Token == "E")
    P = {F.Element.getName(), F.Element.getCode()};
  else if (Token == "C")
    P = {"const " + F.Element.getName() + " *", F.Element.getCode() + "C*"};
  else if (Token == "M")
    P = {F.Element.getName() + " *", F.Element.getCode() + "*"};
  else if (Token == "Cv")
    P = {"const void *", "vC*"};
  else if (Token == "Mv")
    P = {"void *", "v*"};
  else if (Token == "Q")
    P = {"uint64_t", "UWi"};
  else if (Token == "q")
    P = {"int64_t", "SWi"};
  else if (Token == "PQ")
    P = {"uint64_t *", "UWi*"};
  else if (Token == "i")
    P = {"int", "i"};
  else if (Token == "I")
    P = {"int", "Ii", /*IsConstant=*/true};
  else if (Token == "v")
    P = {"void", "v"};
  else
    PrintFatalError(F.R, "unknown type '" + Token + "'");
  Types.push_back(P);
}

static std::vector<VectorFunction> getFunctions(const RecordKeeper &Records) {
  std::vector<VectorFunction> Functions;
  for (const Record *R : Records.getAllDerivedDefinitions("Function")) {
    SmallVector<std::string, 12> Ends;
    for (StringRef End : R->getValueAsListOfStrings("ElementTypes")) {
      if (End.size() != 1) {
        Ends.push_back(End.str());
        continue;
      }
      for (unsigned Bits = End == "f" ? 16 : 8; Bits <= 64; Bits *= 2)
        Ends.push_back((End + Twine(Bits)).str());
    }
    for (StringRef End : Ends) {
      VectorFunction F;
      F.R = R;
      F.Name = R->getName().str();
      if (End != "none") {
        F.Name += ("_" + End).str();
        auto [To, From] = End.split('_');
        F.Element = ElementType(To);
        F.Source = From.empty() ? F.Element : ElementType(From);
      }
      unsigned Count = R->getValueAsInt("Count");
      for (StringRef Token : split(R->getValueAsString("Prototype"), ' '))
        addType(F, Token, Count, F.Types);
      Functions.push_back(std::move(F));
    }
  }
  llvm::sort(Functions, [](const VectorFunction &A, const VectorFunction &B) {
    return A.Name < B.Name;
  });
  return Functions;
}

void clang::EmitBedrockVectorBuiltins(const RecordKeeper &Records,
                                      raw_ostream &OS) {
  std::vector<VectorFunction> Functions = getFunctions(Records);
  emitSourceFileHeader("Builtins of the Bedrock vector functions", OS, Records);

  OS << "#ifdef GET_BEDROCK_VECTOR_ENUMERATORS\n";
  for (const VectorFunction &F : Functions)
    OS << "BI" << F.getBuiltin() << ",\n";
  OS << "#endif // GET_BEDROCK_VECTOR_ENUMERATORS\n\n";

  StringToOffsetTable Table;
  auto GetTypes = [](const VectorFunction &F) {
    std::string Code;
    for (const Parameter &P : F.Types)
      Code += P.Code;
    return Code;
  };
  auto GetAttributes = [](const VectorFunction &F) {
    return F.R->getValueAsBit("HasMemory") ? "n" : "nc";
  };
  for (const VectorFunction &F : Functions) {
    Table.GetOrAddStringOffset(F.getBuiltin());
    Table.GetOrAddStringOffset(GetTypes(F));
    Table.GetOrAddStringOffset(GetAttributes(F));
    Table.GetOrAddStringOffset(F.R->getValueAsString("Extension"));
  }
  OS << "#ifdef GET_BEDROCK_VECTOR_STR_TABLE\n";
  Table.EmitStringTableDef(OS, "BuiltinStrings");
  OS << "#endif // GET_BEDROCK_VECTOR_STR_TABLE\n\n";

  OS << "#ifdef GET_BEDROCK_VECTOR_INFOS\n";
  for (const VectorFunction &F : Functions)
    OS << "Builtin::Info{Builtin::Info::StrOffsets{"
       << *Table.GetStringOffset(F.getBuiltin()) << " /* " << F.Name << " */, "
       << *Table.GetStringOffset(GetTypes(F)) << ", "
       << *Table.GetStringOffset(GetAttributes(F)) << ", "
       << *Table.GetStringOffset(F.R->getValueAsString("Extension"))
       << "}, HeaderDesc::NO_HEADER, ALL_LANGUAGES},\n";
  OS << "#endif // GET_BEDROCK_VECTOR_INFOS\n\n";

  OS << "// BEDROCK_VECTOR_CONSTANT(Builtin, Argument, Low, High)\n"
     << "#ifdef BEDROCK_VECTOR_CONSTANT\n";
  for (const VectorFunction &F : Functions)
    for (auto [I, P] : enumerate(F.arguments()))
      if (P.IsConstant)
        OS << "BEDROCK_VECTOR_CONSTANT(BI" << F.getBuiltin() << ", " << I << ", "
           << F.R->getValueAsInt("Low") << ", " << F.R->getValueAsInt("High")
           << ")\n";
  OS << "#undef BEDROCK_VECTOR_CONSTANT\n"
     << "#endif // BEDROCK_VECTOR_CONSTANT\n\n";

  OS << "// BEDROCK_VECTOR_BUILTIN(Builtin, Intrinsic, Lowering, ElementBits, "
        "Operand)\n"
     << "#ifdef BEDROCK_VECTOR_BUILTIN\n";
  for (const VectorFunction &F : Functions) {
    StringRef Lowering =
        F.R->getValueAsDef("HowToLower")->getValueAsString("Name");
    StringRef Name = F.R->getName();
    std::string Intrinsic = "not_intrinsic";
    if (Lowering == "CallCompare")
      Intrinsic = Name.starts_with("vf") ? "bedrock_vfcmp" : "bedrock_vcmp";
    else if (Lowering == "CallIntrinsic")
      // A predicate has no element size, so the name of the intrinsic gives it.
      Intrinsic = "bedrock_" + (F.Element.Class == 'b' ? F.Name : Name.str());
    OS << "BEDROCK_VECTOR_BUILTIN(BI" << F.getBuiltin() << ", " << Intrinsic
       << ", " << Lowering << ", " << F.Element.Bits << ", "
       << F.R->getValueAsInt("Operand") << ")\n";
  }
  OS << "#undef BEDROCK_VECTOR_BUILTIN\n"
     << "#endif // BEDROCK_VECTOR_BUILTIN\n";
}

void clang::EmitBedrockVectorHeader(const RecordKeeper &Records,
                                    raw_ostream &OS) {
  OS << R"(/*===---- bedrockvectorintrin.h - Bedrock vector functions ------------------===
 *
 * Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
 * See https://llvm.org/LICENSE.txt for license information.
 * SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
 *
 *===-----------------------------------------------------------------------===
 */

#ifndef __BEDROCKVECTORINTRIN_H
#define __BEDROCKVECTORINTRIN_H

#include <stdint.h>

/* Always inline, so that a call is its instruction. */
#define __BEDROCK_VECTOR_FN(EXTENSION)                                         \
  static __inline__ __attribute__((__always_inline__, __nodebug__,             \
                                   __target__(EXTENSION)))

/* The vector length does not change while a program runs. */
__BEDROCK_VECTOR_FN("vector") uint16_t __bedrock_read_vstatus(void) {
  return (uint16_t)__builtin_bedrock_read_vstatus();
}

)";
  for (const VectorFunction &F : getFunctions(Records)) {
    // An argument of an inline function is not a constant expression.
    bool IsMacro = F.hasConstant();
    std::string Parameters, Arguments;
    raw_string_ostream PS(Parameters), AS(Arguments);
    ListSeparator PSeparator, ASeparator;
    for (auto [I, P] : enumerate(F.arguments())) {
      std::string Name = "__a" + utostr(I);
      PS << PSeparator;
      if (!IsMacro)
        PS << P.Name << (P.Name.back() == '*' ? "" : " ");
      PS << Name;
      AS << ASeparator << (IsMacro ? "(" + Name + ")" : Name);
    }
    if (IsMacro) {
      OS << "#define __bedrock_" << F.Name << "(" << Parameters << ") \\\n  "
         << F.getBuiltin() << "(" << Arguments << ")\n";
      continue;
    }
    StringRef Result = F.Types.front().Name;
    OS << "__BEDROCK_VECTOR_FN(\"" << F.R->getValueAsString("Extension")
       << "\") " << Result << "\n__bedrock_" << F.Name << "("
       << (Parameters.empty() ? "void" : Parameters) << ") {\n  "
       << (Result == "void" ? "" : "return ") << F.getBuiltin() << "("
       << Arguments << ");\n}\n";
  }
  OS << R"(
/* The head of a loop over a number of elements. The predicate is a variable, and
 * selects the elements of each iteration. */
)";
  for (unsigned Bits = 8; Bits <= 64; Bits *= 2)
    OS << "#define __bedrock_for_ploop_b" << Bits
       << "(__predicate, __count) \\\n"
       << "  for (uint64_t __bedrock_remaining = (__count), __bedrock_offset = "
          "0; \\\n"
       << "       __bedrock_ploop_b" << Bits
       << "(&__bedrock_remaining, &__bedrock_offset, \\\n"
       << "                           &(__predicate));)\n";
  OS << "\n#undef __BEDROCK_VECTOR_FN\n\n#endif\n";
}
