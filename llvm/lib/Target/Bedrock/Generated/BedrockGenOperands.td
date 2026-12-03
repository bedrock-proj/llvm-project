// Generated from the Bedrock specification. Do not edit.

def RegGENERALRegs : BedrockRegOperand<GENERALRegs>;

def EAEAW8NoIMMKind : BedrockEAOperandKind<0, "EA", 67108799, 8, "">;

def EAEAW8NoIMM : BedrockEAOperand<"EAEAW8NoIMMKind">;

def EAEAW16NoIMMKind : BedrockEAOperandKind<1, "EA", 67108799, 16, "">;

def EAEAW16NoIMM : BedrockEAOperand<"EAEAW16NoIMMKind">;

def EAEAW32NoIMMKind : BedrockEAOperandKind<2, "EA", 67108799, 32, "">;

def EAEAW32NoIMM : BedrockEAOperand<"EAEAW32NoIMMKind">;

def EAEAW64NoIMMKind : BedrockEAOperandKind<3, "EA", 67108799, 64, "">;

def EAEAW64NoIMM : BedrockEAOperand<"EAEAW64NoIMMKind">;

def EAEAW8Kind : BedrockEAOperandKind<4, "EA", 67108863, 8, "">;

def EAEAW8 : BedrockEAOperand<"EAEAW8Kind">;

def EAEAW16Kind : BedrockEAOperandKind<5, "EA", 67108863, 16, "">;

def EAEAW16 : BedrockEAOperand<"EAEAW16Kind">;

def EAEAW32Kind : BedrockEAOperandKind<6, "EA", 67108863, 32, "">;

def EAEAW32 : BedrockEAOperand<"EAEAW32Kind">;

def EAEAW64Kind : BedrockEAOperandKind<7, "EA", 67108863, 64, "">;

def EAEAW64 : BedrockEAOperand<"EAEAW64Kind">;

def FixedImm8 : BedrockFixedImmOperand<"FixedImm8", 8>;

def RegSPFixed : BedrockFixedRegOperand<SPFixed, SP>;

def Imm8uW64 : BedrockImmOperand<"Imm8uW64", 8, 0, 64, 0, 0>;

def Imm16sW64Payload : BedrockImmOperand<"Imm16sW64Payload", 16, 1, 64, 1, 0>;

def Imm32sW64Payload : BedrockImmOperand<"Imm32sW64Payload", 32, 1, 64, 1, 0>;

def Imm8sW8Payload : BedrockImmOperand<"Imm8sW8Payload", 8, 1, 8, 1, 0>;

def Imm8sW16Payload : BedrockImmOperand<"Imm8sW16Payload", 8, 1, 16, 1, 0>;

def Imm8sW32Payload : BedrockImmOperand<"Imm8sW32Payload", 8, 1, 32, 1, 0>;

def Imm8sW64Payload : BedrockImmOperand<"Imm8sW64Payload", 8, 1, 64, 1, 0>;

def Imm16sW16Payload : BedrockImmOperand<"Imm16sW16Payload", 16, 1, 16, 1, 0>;

def Imm16sW32Payload : BedrockImmOperand<"Imm16sW32Payload", 16, 1, 32, 1, 0>;

def Imm32sW32Payload : BedrockImmOperand<"Imm32sW32Payload", 32, 1, 32, 1, 0>;

def Imm64uW64Payload : BedrockImmOperand<"Imm64uW64Payload", 64, 0, 64, 1, 0>;

def Imm6uW0 : BedrockImmOperand<"Imm6uW0", 6, 0, 0, 0, 0>;

def Rel16Payload : BedrockRelOperand<"Rel16Payload", 16, 1, 0>;

def Rel32Payload : BedrockRelOperand<"Rel32Payload", 32, 1, 0>;

def Rel8Payload : BedrockRelOperand<"Rel8Payload", 8, 1, 0>;

def RegGENERALPairs : BedrockRegOperand<GENERALPairs>;

def Imm7uW0 : BedrockImmOperand<"Imm7uW0", 7, 0, 0, 0, 0>;

def Imm16uW0Payload : BedrockImmOperand<"Imm16uW0Payload", 16, 0, 0, 1, 0>;

def Rel8Byte1 : BedrockRelOperand<"Rel8Byte1", 8, 0, 1>;

def RegSEGMENTRegs : BedrockRegOperand<SEGMENTRegs>;

def Imm3uW0A1 : BedrockImmOperand<"Imm3uW0A1", 3, 0, 0, 0, 1>;

def RegCSFixed : BedrockFixedRegOperand<CSFixed, CS>;

def Body : BedrockBodyOperand;

def Imm4uW0 : BedrockImmOperand<"Imm4uW0", 4, 0, 0, 0, 0>;

def Imm8uW64A2 : BedrockImmOperand<"Imm8uW64A2", 8, 0, 64, 0, 2>;

def RegFLOATRegs : BedrockRegOperand<FLOATRegs>;

def EAFEAW32Kind : BedrockEAOperandKind<8, "FEA", 33554431, 32, "">;

def EAFEAW32 : BedrockEAOperand<"EAFEAW32Kind">;

def EAFEAW64Kind : BedrockEAOperandKind<9, "FEA", 33554431, 64, "">;

def EAFEAW64 : BedrockEAOperand<"EAFEAW64Kind">;

def EAFEAW32NoIMMKind : BedrockEAOperandKind<10, "FEA", 33554430, 32, "">;

def EAFEAW32NoIMM : BedrockEAOperand<"EAFEAW32NoIMMKind">;

def EAFEAW64NoIMMKind : BedrockEAOperandKind<11, "FEA", 33554430, 64, "">;

def EAFEAW64NoIMM : BedrockEAOperand<"EAFEAW64NoIMMKind">;

def EAFEAW16NoIMMKind : BedrockEAOperandKind<12, "FEA", 33554430, 16, "">;

def EAFEAW16NoIMM : BedrockEAOperand<"EAFEAW16NoIMMKind">;

def Imm8uW0PayloadA3 : BedrockImmOperand<"Imm8uW0PayloadA3", 8, 0, 0, 1, 3>;

def RegFLOATPairs : BedrockRegOperand<FLOATPairs>;

def RegVECTORRegs : BedrockRegOperand<VECTORRegs>;

def Imm8uW8Payload : BedrockImmOperand<"Imm8uW8Payload", 8, 0, 8, 1, 0>;

def Imm16uW16Payload : BedrockImmOperand<"Imm16uW16Payload", 16, 0, 16, 1, 0>;

def Imm32uW32Payload : BedrockImmOperand<"Imm32uW32Payload", 32, 0, 32, 1, 0>;

def RegPREDICATERegs : BedrockRegOperand<PREDICATERegs>;

def EAVEAW8Kind : BedrockEAOperandKind<13, "VEA", 4194303, 8, "">;

def EAVEAW8 : BedrockEAOperand<"EAVEAW8Kind">;

def EAVEAW16Kind : BedrockEAOperandKind<14, "VEA", 4194303, 16, "">;

def EAVEAW16 : BedrockEAOperand<"EAVEAW16Kind">;

def EAVEAW32Kind : BedrockEAOperandKind<15, "VEA", 4194303, 32, "">;

def EAVEAW32 : BedrockEAOperand<"EAVEAW32Kind">;

def EAVEAW64Kind : BedrockEAOperandKind<16, "VEA", 4194303, 64, "">;

def EAVEAW64 : BedrockEAOperand<"EAVEAW64Kind">;

def Imm8sW0Payload : BedrockImmOperand<"Imm8sW0Payload", 8, 1, 0, 1, 0>;

def EAEAWPREDICATENoIMMKind : BedrockEAOperandKind<17, "EA", 67108799, 0, "PREDICATE">;

def EAEAWPREDICATENoIMM : BedrockEAOperand<"EAEAWPREDICATENoIMMKind">;

def : BedrockAllowedValue<1, 1, 4>;

def : BedrockAllowedValue<2, 1, 255>;

def : BedrockAllowedValue<3, 0, 9>;

def : BedrockAllowedValue<3, 16, 30>;

def : BedrockAllowedValue<3, 32, 46>;
