//===-- BedrockGenCallingConv.td - the C ABI -------*- tablegen -*-===//
//
// The registers of the C ABI. The argument state machine consumes BedrockGenCABI.inc; TableGen owns
// the declarative return and call-preserved register records below.
//
//===----------------------------------------------------------------------===//

def RetCC_Bedrock : CallingConv<[
  CCIfType<[i1, i8, i16, i32], CCPromoteToType<i64>>,
  CCIfType<[i64], CCAssignToReg<[R0, R1]>>,
  CCIfType<[f32, f64], CCAssignToReg<[F0, F1, F2, F3]>>,
  CCIfType<[nxv16i8, nxv8i16, nxv4i32, nxv2i64, nxv8f16, nxv4f32, nxv2f64],
           CCAssignToReg<[V0, V1, V2, V3]>>,
  CCIfType<[nxv16i1, nxv8i1, nxv4i1, nxv2i1], CCAssignToReg<[P0]>>
]>;

def CSR_Bedrock_Save : CalleeSavedRegs<
  (add R8,
       R9,
       R10,
       R11,
       R12,
       R13,
       R14,
       R15,
       F8,
       F9,
       F10,
       F11,
       F12,
       F13,
       F14,
       F15,
       (sequence "V%u", 16, 31),
       (sequence "P%u", 8, 15))>;

// Non-allocatable architectural state is excluded from PEI spills but
// remains present in the complete C ABI call-preserved mask. A call keeps the
// enables and the modes of FFLAGS, which are all that an operation reads. It can
// set the flags, and a read of the whole register has side effects.
def CSR_Bedrock : CalleeSavedRegs<
  (add R8,
       R9,
       R10,
       R11,
       R12,
       R13,
       R14,
       R15,
       F8,
       F9,
       F10,
       F11,
       F12,
       F13,
       F14,
       F15,
       (sequence "V%u", 16, 31),
       (sequence "P%u", 8, 15),
       FFLAGS,
       CS,
       DS,
       SS,
       XS,
       GS0)>;
