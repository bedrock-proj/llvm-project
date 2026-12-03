// Generated from the Bedrock specification. Do not edit.

def FixedImm8 : BedrockFixedImmOperand<"FixedImm8", 8>;

def RegSPFixed : BedrockFixedRegOperand<SPFixed, SP>;

def RegGENERALRegs : BedrockRegOperand<GENERALRegs>;

def Imm8uW64 : BedrockImmOperand<"Imm8uW64", 8, 0, 64, 0>;

def Imm16sW64Payload : BedrockImmOperand<"Imm16sW64Payload", 16, 1, 64, 1>;

def Imm32sW64Payload : BedrockImmOperand<"Imm32sW64Payload", 32, 1, 64, 1>;

def EAEAW8NoIMMKind : BedrockEAOperandKind<0, "EA", 67108799, 8>;

def EAEAW8NoIMM : BedrockEAOperand<"EAEAW8NoIMMKind">;

def EAEAW16NoIMMKind : BedrockEAOperandKind<1, "EA", 67108799, 16>;

def EAEAW16NoIMM : BedrockEAOperand<"EAEAW16NoIMMKind">;

def EAEAW32NoIMMKind : BedrockEAOperandKind<2, "EA", 67108799, 32>;

def EAEAW32NoIMM : BedrockEAOperand<"EAEAW32NoIMMKind">;

def EAEAW64NoIMMKind : BedrockEAOperandKind<3, "EA", 67108799, 64>;

def EAEAW64NoIMM : BedrockEAOperand<"EAEAW64NoIMMKind">;

def EAEAW8Kind : BedrockEAOperandKind<4, "EA", 67108863, 8>;

def EAEAW8 : BedrockEAOperand<"EAEAW8Kind">;

def EAEAW16Kind : BedrockEAOperandKind<5, "EA", 67108863, 16>;

def EAEAW16 : BedrockEAOperand<"EAEAW16Kind">;

def EAEAW32Kind : BedrockEAOperandKind<6, "EA", 67108863, 32>;

def EAEAW32 : BedrockEAOperand<"EAEAW32Kind">;

def EAEAW64Kind : BedrockEAOperandKind<7, "EA", 67108863, 64>;

def EAEAW64 : BedrockEAOperand<"EAEAW64Kind">;

def Imm8sW8Payload : BedrockImmOperand<"Imm8sW8Payload", 8, 1, 8, 1>;

def Imm8sW16Payload : BedrockImmOperand<"Imm8sW16Payload", 8, 1, 16, 1>;

def Imm8sW32Payload : BedrockImmOperand<"Imm8sW32Payload", 8, 1, 32, 1>;

def Imm8sW64Payload : BedrockImmOperand<"Imm8sW64Payload", 8, 1, 64, 1>;

def Imm16sW16Payload : BedrockImmOperand<"Imm16sW16Payload", 16, 1, 16, 1>;

def Imm16sW32Payload : BedrockImmOperand<"Imm16sW32Payload", 16, 1, 32, 1>;

def Imm32sW32Payload : BedrockImmOperand<"Imm32sW32Payload", 32, 1, 32, 1>;

def Imm64uW64Payload : BedrockImmOperand<"Imm64uW64Payload", 64, 0, 64, 1>;
