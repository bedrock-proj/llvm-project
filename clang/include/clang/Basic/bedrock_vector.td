//===--- bedrock_vector.td - The vector functions of Bedrock --------------===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//
//
// The functions of <bedrockvectorintrin.h>. The tables of the Bedrock C target
// interface are the source of this list. The header, the builtins and the code
// that lowers them come from it.
//
//===----------------------------------------------------------------------===//

// How the front end lowers a builtin.
class Lowering<string name> {
  string Name = name;
}
// A call of the intrinsic that has the name of the function.
def CallIntrinsic : Lowering<"CallIntrinsic">;
// The same with Operand as the last argument.
def CallCompare : Lowering<"CallCompare">;
// The others are operations that IR has.
def Splat : Lowering<"Splat">;
def Zero : Lowering<"Zero">;
def ElementNumbers : Lowering<"ElementNumbers">;
def Bitcast : Lowering<"Bitcast">;
def LoadOthers : Lowering<"LoadOthers">;
def LoadZero : Lowering<"LoadZero">;
def Store : Lowering<"Store">;
def LoadTuple : Lowering<"LoadTuple">;
def StoreTuple : Lowering<"StoreTuple">;
def CreateTuple : Lowering<"CreateTuple">;
def GetVector : Lowering<"GetVector">;
def GatherStride : Lowering<"GatherStride">;
def GatherAddress : Lowering<"GatherAddress">;
def GatherOffset : Lowering<"GatherOffset">;
def GatherIndex : Lowering<"GatherIndex">;
def ScatterStride : Lowering<"ScatterStride">;
def ScatterAddress : Lowering<"ScatterAddress">;
def ScatterOffset : Lowering<"ScatterOffset">;
def ScatterIndex : Lowering<"ScatterIndex">;
def And : Lowering<"And">;
def Or : Lowering<"Or">;
def Xor : Lowering<"Xor">;
def Not : Lowering<"Not">;
def Select : Lowering<"Select">;
def LoadPredicate : Lowering<"LoadPredicate">;
def StorePredicate : Lowering<"StorePredicate">;
def TestAny : Lowering<"TestAny">;
def TestNone : Lowering<"TestNone">;
def TestAll : Lowering<"TestAll">;
def Loop : Lowering<"Loop">;
def ElementCount : Lowering<"ElementCount">;
def AddElementCount : Lowering<"AddElementCount">;

// Prototype has the type of the result and then of each argument:
//   V, W    the vector of the element type, and of the source element type
//   U, S    the vector of the unsigned or signed integer of the same size
//   T       the tuple of Count vectors V
//   VxN     Count arguments of the type V
//   P       the predicate
//   E       an element
//   C, M    a pointer to constant or to other elements
//   Q, q    uint64_t and int64_t
//   i       int
//   I       a constant from Low through High
//   PQ, PP  a pointer to uint64_t or to a predicate
//   Cv, Mv  a pointer to constant or to other bytes
//   v       void
// ElementTypes has the ends of the names. s, u, f and b stand for all sizes, and
// none is one function without an end.
class Function<string prototype, list<string> elementTypes,
               Lowering lowering = CallIntrinsic> {
  string Name = NAME;
  string Prototype = prototype;
  list<string> ElementTypes = elementTypes;
  Lowering HowToLower = lowering;
  int Operand = 0;
  int Count = 1;
  int Low = 0;
  int High = 0;
  string Extension = "vector";
  bit HasMemory = false;
}
class FloatFunction<string prototype, list<string> elementTypes,
                    Lowering lowering = CallIntrinsic>
    : Function<prototype, elementTypes, lowering> {
  let Extension = "vectorfp";
}

// Integer arithmetic.
foreach N = ["vadd", "vsub", "vmul", "vand", "vor", "vxor"] in
  def N : Function<"V P V V", ["s", "u"]>;
foreach N = ["vmulhs", "vmaxs", "vmins"] in
  def N : Function<"V P V V", ["s"]>;
foreach N = ["vmulhu", "vmaxu", "vminu"] in
  def N : Function<"V P V V", ["u"]>;
foreach N = ["vmulhsu", "vsar"] in
  def N : Function<"V P V U", ["s"]>;
foreach N = ["vshl", "vrol", "vror"] in
  def N : Function<"V P V U", ["s", "u"]>;
def vshr : Function<"V P V U", ["u"]>;
def vabs : Function<"V P V V", ["s"]>;
foreach N = ["vneg", "vnot"] in
  def N : Function<"V P V V", ["s", "u"]>;
def vrevbyte
    : Function<"V P V V", ["s16", "s32", "s64", "u16", "u32", "u64"]>;
foreach N = ["vcls", "vclz", "vcts", "vctz", "vpopcnt"] in
  def N : Function<"V P V V", ["u"]>;

// Floating-point arithmetic.
foreach N = ["vfadd", "vfsub", "vfmul", "vfdiv", "vfmax", "vfmin", "vfcopysign",
             "vfabs", "vfneg", "vfsqrt", "vfint", "vfround", "vffloor",
             "vfceil", "vftrunc"] in
  def N : FloatFunction<"V P V V", ["f"]>;
foreach N = ["vfmadd", "vfmsub", "vfnmadd", "vfnmsub"] in
  def N : FloatFunction<"V P V V V", ["f"]>;
def vfclass : FloatFunction<"V P V W", ["u16_f16", "u32_f32", "u64_f64"]>;

// Element type changes.
class Change<list<string> elementTypes> : Function<"V P V W", elementTypes>;
def vextsw : Change<["s16_s8"]>;
def vextzw : Change<["u16_u8"]>;
def vextsl : Change<["s32_s8", "s32_s16"]>;
def vextzl : Change<["u32_u8", "u32_u16"]>;
def vextsq : Change<["s64_s8", "s64_s16", "s64_s32"]>;
def vextzq : Change<["u64_u8", "u64_u16", "u64_u32"]>;
def vtruncb : Change<["s8_s16", "s8_s32", "s8_s64", "u8_u16", "u8_u32",
                      "u8_u64"]>;
def vtruncw : Change<["s16_s32", "s16_s64", "u16_u32", "u16_u64"]>;
def vtruncl : Change<["s32_s64", "u32_u64"]>;
class Convert<list<string> elementTypes>
    : FloatFunction<"V P V W", elementTypes>;
def vfcvtl : Convert<["s32_f16", "s32_f32", "s32_f64"]>;
def vfcvtul : Convert<["u32_f16", "u32_f32", "u32_f64"]>;
def vfcvtq : Convert<["s64_f16", "s64_f32", "s64_f64"]>;
def vfcvtuq : Convert<["u64_f16", "u64_f32", "u64_f64"]>;
def vfcvth : Convert<["f16_f32", "f16_f64", "f16_s32", "f16_s64"]>;
def vfcvtuh : Convert<["f16_u32", "f16_u64"]>;
def vfcvts : Convert<["f32_f16", "f32_f64", "f32_s32", "f32_s64"]>;
def vfcvtus : Convert<["f32_u32", "f32_u64"]>;
def vfcvtd : Convert<["f64_f16", "f64_f32", "f64_s32", "f64_s64"]>;
def vfcvtud : Convert<["f64_u32", "f64_u64"]>;

// Comparisons. The operand is the number of the condition.
class Condition<string name, int number, list<string> elementTypes> {
  string Name = name;
  int Number = number;
  list<string> ElementTypes = elementTypes;
}
foreach C = [Condition<"eq", 2, ["s", "u"]>, Condition<"ne", 3, ["s", "u"]>,
             Condition<"ult", 4, ["u"]>, Condition<"uge", 5, ["u"]>,
             Condition<"mi", 6, ["s"]>, Condition<"pl", 7, ["s"]>,
             Condition<"vs", 8, ["s"]>, Condition<"vc", 9, ["s"]>,
             Condition<"ule", 10, ["u"]>, Condition<"ugt", 11, ["u"]>,
             Condition<"lt", 12, ["s"]>, Condition<"ge", 13, ["s"]>,
             Condition<"le", 14, ["s"]>, Condition<"gt", 15, ["s"]>] in
  def vcmp#C.Name : Function<"P P V V", C.ElementTypes, CallCompare> {
    let Operand = C.Number;
  }
foreach C = [Condition<"gt", 1, ["f"]>, Condition<"eq", 2, ["f"]>,
             Condition<"ge", 3, ["f"]>, Condition<"lt", 4, ["f"]>,
             Condition<"lg", 5, ["f"]>, Condition<"le", 6, ["f"]>,
             Condition<"or", 7, ["f"]>, Condition<"un", 8, ["f"]>,
             Condition<"ugt", 9, ["f"]>, Condition<"ueq", 10, ["f"]>,
             Condition<"uge", 11, ["f"]>, Condition<"ult", 12, ["f"]>,
             Condition<"ne", 13, ["f"]>, Condition<"ule", 14, ["f"]>] in
  def vfcmp#C.Name : FloatFunction<"P P V V", C.ElementTypes, CallCompare> {
    let Operand = C.Number;
  }
foreach N = ["vtestz", "vtestnz"] in
  def N : Function<"P P V V", ["s", "u"]>;

// Reductions.
foreach N = ["vredadd", "vredand", "vredor", "vredxor"] in
  def N : Function<"E P V", ["s", "u"]>;
foreach N = ["vredmaxs", "vredmins"] in
  def N : Function<"E P V", ["s"]>;
foreach N = ["vredmaxu", "vredminu"] in
  def N : Function<"E P V", ["u"]>;
foreach N = ["vfredmax", "vfredmin"] in
  def N : FloatFunction<"E P V", ["f"]>;
def vfredadd : FloatFunction<"E P E V", ["f"]>;

// Element moves.
foreach N = ["vmov", "vziplo", "vziphi", "vuziplo", "vuziphi", "vtrnlo",
             "vtrnhi"] in
  def N : Function<"V P V V", ["s", "u", "f"]>;
def vperm : Function<"V P V U", ["s", "u", "f"]>;
let High = 63 in {
def vslice : Function<"V P V V I", ["s", "u", "f"]>;
def vslideup : Function<"V P V I", ["s", "u", "f"]>;
def vslidedn : Function<"V P V I", ["s", "u", "f"]>;
}
def vdup : Function<"V E", ["s", "u"], Splat>;
def vinsert : Function<"V V E Q", ["s", "u"]>;
def vextract : Function<"E V Q", ["s", "u"]>;
def vfdup : FloatFunction<"V E", ["f"], Splat>;
def vfinsert : FloatFunction<"V V E Q", ["f"]>;
def vfextract : FloatFunction<"E V Q", ["f"]>;
def vindex : Function<"V", ["u"], ElementNumbers>;
def vclr : Function<"V", ["s", "u", "f"], Zero>;

// Memory.
let HasMemory = true in {
def vmov_load : Function<"V P V C", ["s", "u", "f"], LoadOthers>;
def vmovz : Function<"V P C", ["s", "u", "f"], LoadZero>;
def vmov_store : Function<"v P V M", ["s", "u", "f"], Store>;
foreach N = [2, 3, 4] in {
  let Count = N in {
  def vmovuzip#N : Function<"T P C", ["s", "u", "f"], LoadTuple>;
  def vmovzip#N : Function<"v P T M", ["s", "u", "f"], StoreTuple>;
  }
}
defvar Addresses = ["s32", "s64", "u32", "u64", "f32", "f64"];
def vgather_stride : Function<"V P V C q", ["s", "u", "f"], GatherStride>;
def vgather_address : Function<"V P V U", Addresses, GatherAddress>;
def vgather_offset : Function<"V P V C S", ["s", "u", "f"], GatherOffset>;
def vgather_index : Function<"V P V C U", ["s", "u", "f"], GatherIndex>;
def vscatter_stride : Function<"v P V M q", ["s", "u", "f"], ScatterStride>;
def vscatter_address : Function<"v P V U", Addresses, ScatterAddress>;
def vscatter_offset : Function<"v P V M S", ["s", "u", "f"], ScatterOffset>;
def vscatter_index : Function<"v P V M U", ["s", "u", "f"], ScatterIndex>;
}

// Tuples.
foreach N = [2, 3, 4] in {
  let Count = N, High = !sub(N, 1) in {
  def vcreate#N : Function<"T VxN", ["s", "u", "f"], CreateTuple>;
  def vget#N : Function<"V T I", ["s", "u", "f"], GetVector>;
  }
}

// Types.
defvar AllTypes = ["s8", "u8", "s16", "u16", "s32", "u32", "s64", "u64", "f16",
                   "f32", "f64"];
def vreinterpret
    : Function<"V W",
               !foldl([]<string>, AllTypes, All, To,
                      !listconcat(All,
                                  !foreach(From,
                                           !filter(T, AllTypes, !ne(T, To)),
                                           To#"_"#From))),
               Bitcast>;

// Predicates.
def pand : Function<"P P P", ["none"], And>;
def por : Function<"P P P", ["none"], Or>;
def pxor : Function<"P P P", ["none"], Xor>;
def pnot : Function<"P P", ["none"], Not>;
def psel : Function<"P P P P", ["none"], Select>;
def pfalse : Function<"P", ["none"], Zero>;
let HasMemory = true in {
def pmov_load : Function<"P Cv", ["none"], LoadPredicate>;
def pmov_store : Function<"v P Mv", ["none"], StorePredicate>;
}
def ptest_any : Function<"i P P", ["none"], TestAny>;
def ptest_none : Function<"i P P", ["none"], TestNone>;
def ptest_all : Function<"i P P", ["none"], TestAll>;
def ptrue : Function<"P", ["b"]>;
foreach N = ["phead", "ptail"] in
  def N : Function<"P Q", ["b"]>;
foreach N = ["pcount", "pfirst", "plast"] in
  def N : Function<"Q P", ["b"]>;
foreach N = ["ppacklo", "ppackhi"] in
  def N : Function<"P P", ["b16", "b32", "b64"]>;
foreach N = ["punpklo", "punpkhi"] in
  def N : Function<"P P", ["b8", "b16", "b32"]>;
def pperm : Function<"P P U", ["b"]>;
let High = 63 in {
def pslice : Function<"P P P I", ["b"]>;
def pslideup : Function<"P P I", ["b"]>;
def pslidedn : Function<"P P I", ["b"]>;
}
foreach N = ["pziplo", "pziphi", "puziplo", "puziphi", "ptrnlo", "ptrnhi"] in
  def N : Function<"P P P", ["b"]>;

// Element counts.
def vecnt : Function<"Q", ["b"], ElementCount>;
let Low = -128, High = 127 in
def vecadd : Function<"Q Q I", ["b"], AddElementCount>;

// Loops.
let HasMemory = true in
def ploop : Function<"i PQ PQ PP", ["b"], Loop>;
