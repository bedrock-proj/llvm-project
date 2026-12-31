//===-- BedrockRegisterInfo.td - Bedrock registers ---------*- tablegen -*-===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//

class BedrockReg<bits<5> encoding, int dwarf, string name> : Register<name> {
  let Namespace = "Bedrock";
  let HWEncoding{4-0} = encoding;
  let DwarfNumbers = [dwarf];
}

foreach I = 0-15 in
  def R#I : BedrockReg<I, I, "r"#I>;

def SP : BedrockReg<0, 16, "sp">;
def PC : BedrockReg<0, 17, "pc">;
def FLAGS : BedrockReg<0, 18, "flags">;
def STATUS : BedrockReg<0, 19, "status">;

// The segment registers. No instruction field names CS.
foreach I = 0-15 in
  def F#I : BedrockReg<I, !add(I, 32), "f"#I>;
def FFLAGS : BedrockReg<0, 57, "fflags">;
def FSTATUS : BedrockReg<0, 58, "fstatus">;

def CS : BedrockReg<0, 48, "cs">;
def DS : BedrockReg<0, 49, "ds">;
def SS : BedrockReg<1, 50, "ss">;
def XS : BedrockReg<2, 51, "xs">;
foreach I = 0-4 in
  def GS#I : BedrockReg<!add(I, 3), !add(I, 52), "gs"#I>;

foreach I = 0-31 in
  def V#I : BedrockReg<I, !add(I, 64), "v"#I>;
foreach I = 0-15 in
  def P#I : BedrockReg<I, !add(I, 96), "p"#I>;

// An operand of inline assembly takes the first type, so i64 comes first.
def GPR64 : RegisterClass<"Bedrock", [i64, i32], 64, (sequence "R%u", 0, 15)> {
  // A spill keeps the whole register for either type.
  let Size = 64;
}

// What can hold the target of a tail call: no register that the epilogue
// restores.
def TailGPR64 : RegisterClass<"Bedrock", [i64, i32], 64,
                              (sequence "R%u", 0, 7)> {
  let Size = 64;
}

// The registers of FPR64 for a float operand of inline assembly, which would
// become a double in a class whose first type is f64.
def FPR32 : RegisterClass<"Bedrock", [f32], 64, (sequence "F%u", 0, 15)> {
  let Size = 64;
}
// A value of fewer bits is in the low bits, and a spill keeps the whole register.
def FPR64 : RegisterClass<"Bedrock", [f64, f32], 64, (sequence "F%u", 0, 15)> {
  let Size = 64;
}

// The sizes are those of the least VLEN, where vscale is 1.
def VR : RegisterClass<"Bedrock",
                       [nxv16i8, nxv8i16, nxv4i32, nxv2i64, nxv4f32, nxv2f64,
                        nxv2f32],
                       128, (sequence "V%u", 0, 31)> {
  let Size = 128;
}

// The tuples of vector registers that one operand names. A trio leaves out the
// last register of the quad.
let Namespace = "Bedrock" in
foreach I = 0-3 in
  def vsub#I : SubRegIndex<128, -1>;

class VRTuples<string name, int count, int step>
    : RegisterTuples<!foreach(I, !range(count), !cast<SubRegIndex>("vsub"#I)),
                     !foreach(I, !range(count),
                              (add (decimate (rotl VR, I), step))),
                     !foreach(I, !range(!div(32, step)), name#I)>;
def VPAIR : VRTuples<"vpair", 2, 2>;
def VTRIO : VRTuples<"vtrio", 3, 4>;
def VQUAD : VRTuples<"vquad", 4, 4>;

class VRTupleClass<VRTuples tuples, int count>
    : RegisterClass<"Bedrock", [untyped], 128, (add tuples)> {
  let Size = !mul(128, count);
}
def VRPair : VRTupleClass<VPAIR, 2>;
def VRTrio : VRTupleClass<VTRIO, 3>;
def VRQuad : VRTupleClass<VQUAD, 4>;

// A bit for each byte of a vector. An element has the bit of its first byte.
def PR : RegisterClass<"Bedrock", [nxv16i1, nxv8i1, nxv4i1, nxv2i1], 16,
                       (sequence "P%u", 0, 15)> {
  let Size = 16;
}

let isAllocatable = 0 in {
def SREG : RegisterClass<"Bedrock", [i64], 64,
                         (add DS, SS, XS, (sequence "GS%u", 0, 4))>;
def FlagsClass : RegisterClass<"Bedrock", [i32], 32, (add FLAGS)> {
  let CopyCost = -1;
}
}

// What the base of an EA can be.
def EABase : RegisterClass<"Bedrock", [i64], 64, (add GPR64, SP, PC)>;
