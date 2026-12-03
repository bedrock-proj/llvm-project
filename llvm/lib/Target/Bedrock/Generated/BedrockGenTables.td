// Generated from the Bedrock specification. Do not edit.

def : BedrockOpcodeSpace<"EXTRASHORT", 1, 128, 0, 0, 8, 0, 0, 1>;

def : BedrockOpcodeSpace<"SHORT", 2, 192, 128, 0, 8, 0, 0, 2>;

def : BedrockOpcodeSpace<"MEDIUM", 6, 192, 192, 1, 8, 0, 239, 3>;

def : BedrockOpcodeSpace<"LONG", 6, 192, 192, 1, 8, 240, 251, 4>;

def : BedrockOpcodeSpace<"EXTRALONG", 6, 192, 192, 1, 8, 252, 253, 5>;

def : BedrockOpcodeSpace<"XXLONG", 6, 192, 192, 1, 8, 254, 254, 6>;

def : BedrockOpcodeSpace<"CUSTOM", 6, 192, 192, 1, 8, 255, 255, 5>;

def : BedrockLengthField<2, 4, 3, 15>;

def : BedrockEAEncoding<"EA", "GPR", 0, EAMemory, 7, 112, 0, 0, 0, 0, 0, 0, [{0}], 0, 4, [{Bedrock::GENERALRegsRegClassID}], [{Bedrock::NoRegister}], EANoUpdate, 0, 0, [{0}], EANoUpdate>;

def : BedrockEAEncoding<"EA", "GPRDISP", 1, EAMemory, 7, 67, 64, 0, 8, 1, 0, 0, [{0}], 2, 4, [{Bedrock::GENERALRegsRegClassID}], [{Bedrock::NoRegister}], EANoUpdate, 0, 0, [{0}], EANoUpdate>;

def : BedrockEAEncoding<"EA", "GPRDISP", 1, EAMemory, 7, 67, 65, 0, 16, 1, 0, 0, [{0}], 2, 4, [{Bedrock::GENERALRegsRegClassID}], [{Bedrock::NoRegister}], EANoUpdate, 0, 0, [{0}], EANoUpdate>;

def : BedrockEAEncoding<"EA", "GPRDISP", 1, EAMemory, 7, 67, 66, 0, 32, 1, 0, 0, [{0}], 2, 4, [{Bedrock::GENERALRegsRegClassID}], [{Bedrock::NoRegister}], EANoUpdate, 0, 0, [{0}], EANoUpdate>;

def : BedrockEAEncoding<"EA", "GPRDISP", 1, EAMemory, 7, 67, 67, 0, 64, 0, 0, 0, [{0}], 2, 4, [{Bedrock::GENERALRegsRegClassID}], [{Bedrock::NoRegister}], EANoUpdate, 0, 0, [{0}], EANoUpdate>;

def : BedrockEAEncoding<"EA", "SPDISP", 2, EAMemory, 7, 127, 16, 0, 8, 1, 0, 0, [{0}], 0, 0, [{0}], [{Bedrock::SP}], EANoUpdate, 0, 0, [{0}], EANoUpdate>;

def : BedrockEAEncoding<"EA", "SPDISP", 2, EAMemory, 7, 127, 17, 0, 16, 1, 0, 0, [{0}], 0, 0, [{0}], [{Bedrock::SP}], EANoUpdate, 0, 0, [{0}], EANoUpdate>;

def : BedrockEAEncoding<"EA", "SPDISP", 2, EAMemory, 7, 127, 18, 0, 32, 1, 0, 0, [{0}], 0, 0, [{0}], [{Bedrock::SP}], EANoUpdate, 0, 0, [{0}], EANoUpdate>;

def : BedrockEAEncoding<"EA", "SPDISP", 2, EAMemory, 7, 127, 19, 0, 64, 0, 0, 0, [{0}], 0, 0, [{0}], [{Bedrock::SP}], EANoUpdate, 0, 0, [{0}], EANoUpdate>;

def : BedrockEAEncoding<"EA", "PCDISP", 3, EAMemory, 7, 127, 20, 0, 8, 1, 0, 0, [{0}], 0, 0, [{0}], [{Bedrock::PC}], EANoUpdate, 0, 0, [{0}], EANoUpdate>;

def : BedrockEAEncoding<"EA", "PCDISP", 3, EAMemory, 7, 127, 21, 0, 16, 1, 0, 0, [{0}], 0, 0, [{0}], [{Bedrock::PC}], EANoUpdate, 0, 0, [{0}], EANoUpdate>;

def : BedrockEAEncoding<"EA", "PCDISP", 3, EAMemory, 7, 127, 22, 0, 32, 1, 0, 0, [{0}], 0, 0, [{0}], [{Bedrock::PC}], EANoUpdate, 0, 0, [{0}], EANoUpdate>;

def : BedrockEAEncoding<"EA", "PCDISP", 3, EAMemory, 7, 127, 23, 0, 64, 0, 0, 0, [{0}], 0, 0, [{0}], [{Bedrock::PC}], EANoUpdate, 0, 0, [{0}], EANoUpdate>;

def : BedrockEAEncoding<"EA", "SP", 4, EAMemory, 7, 127, 24, 0, 0, 0, 0, 0, [{0}], 0, 0, [{0}], [{Bedrock::SP}], EANoUpdate, 0, 0, [{0}], EANoUpdate>;

def : BedrockEAEncoding<"EA", "ABS", 5, EAMemory, 7, 127, 26, 0, 32, 1, 0, 0, [{0}], 0, 0, [{0}], [{Bedrock::NoRegister}], EANoUpdate, 0, 0, [{0}], EANoUpdate>;

def : BedrockEAEncoding<"EA", "ABS", 5, EAMemory, 7, 127, 27, 0, 64, 0, 0, 0, [{0}], 0, 0, [{0}], [{Bedrock::NoRegister}], EANoUpdate, 0, 0, [{0}], EANoUpdate>;

def : BedrockEAEncoding<"EA", "IMM", 6, EAImmediate, 7, 127, 28, 0, 8, 1, 0, 0, [{0}], 0, 0, [{0}], [{Bedrock::NoRegister}], EANoUpdate, 0, 0, [{0}], EANoUpdate>;

def : BedrockEAEncoding<"EA", "IMM", 6, EAImmediate, 7, 127, 29, 0, 16, 1, 0, 0, [{0}], 0, 0, [{0}], [{Bedrock::NoRegister}], EANoUpdate, 0, 0, [{0}], EANoUpdate>;

def : BedrockEAEncoding<"EA", "IMM", 6, EAImmediate, 7, 127, 30, 0, 32, 1, 0, 0, [{0}], 0, 0, [{0}], [{Bedrock::NoRegister}], EANoUpdate, 0, 0, [{0}], EANoUpdate>;

def : BedrockEAEncoding<"EA", "IMM", 6, EAImmediate, 7, 127, 31, 0, 64, 0, 0, 0, [{0}], 0, 0, [{0}], [{Bedrock::NoRegister}], EANoUpdate, 0, 0, [{0}], EANoUpdate>;

def : BedrockEAEncoding<"EA", "EXT", 7, EAEscape, 7, 127, 48, 1, 8, 1, 0, 0, [{0}], 0, 0, [{0}], [{Bedrock::NoRegister}], EANoUpdate, 0, 0, [{0}], EANoUpdate>;

def : BedrockEAEncoding<"EA", "EXT", 7, EAEscape, 7, 127, 49, 1, 16, 1, 0, 0, [{0}], 0, 0, [{0}], [{Bedrock::NoRegister}], EANoUpdate, 0, 0, [{0}], EANoUpdate>;

def : BedrockEAEncoding<"EA", "EXT", 7, EAEscape, 7, 127, 50, 1, 32, 1, 0, 0, [{0}], 0, 0, [{0}], [{Bedrock::NoRegister}], EANoUpdate, 0, 0, [{0}], EANoUpdate>;

def : BedrockEAEncoding<"EA", "EXT", 7, EAEscape, 7, 127, 51, 1, 64, 0, 0, 0, [{0}], 0, 0, [{0}], [{Bedrock::NoRegister}], EANoUpdate, 0, 0, [{0}], EANoUpdate>;

def : BedrockEAEncoding<"EA", "EXT", 7, EAEscape, 7, 127, 52, 1, 0, 0, 0, 0, [{0}], 0, 0, [{0}], [{Bedrock::NoRegister}], EANoUpdate, 0, 0, [{0}], EANoUpdate>;

def : BedrockEAEncoding<"EA", "EXT", 7, EAEscape, 7, 127, 56, 2, 8, 1, 0, 0, [{0}], 0, 0, [{0}], [{Bedrock::NoRegister}], EANoUpdate, 0, 0, [{0}], EANoUpdate>;

def : BedrockEAEncoding<"EA", "EXT", 7, EAEscape, 7, 127, 57, 2, 16, 1, 0, 0, [{0}], 0, 0, [{0}], [{Bedrock::NoRegister}], EANoUpdate, 0, 0, [{0}], EANoUpdate>;

def : BedrockEAEncoding<"EA", "EXT", 7, EAEscape, 7, 127, 58, 2, 32, 1, 0, 0, [{0}], 0, 0, [{0}], [{Bedrock::NoRegister}], EANoUpdate, 0, 0, [{0}], EANoUpdate>;

def : BedrockEAEncoding<"EA", "EXT", 7, EAEscape, 7, 127, 59, 2, 64, 0, 0, 0, [{0}], 0, 0, [{0}], [{Bedrock::NoRegister}], EANoUpdate, 0, 0, [{0}], EANoUpdate>;

def : BedrockEAEncoding<"EA", "EXT", 7, EAEscape, 7, 127, 60, 2, 0, 0, 0, 0, [{0}], 0, 0, [{0}], [{Bedrock::NoRegister}], EANoUpdate, 0, 0, [{0}], EANoUpdate>;

def : BedrockEAEncoding<"EA", "SEGBASE", 8, EAExtended, 8, 128, 0, 0, 0, 0, 4, 3, [{Bedrock::SEGMENTRegsRegClassID}], 0, 4, [{Bedrock::GENERALRegsRegClassID}], [{Bedrock::NoRegister}], EANoUpdate, 0, 0, [{0}], EANoUpdate>;

def : BedrockEAEncoding<"EA", "SEGZERO", 9, EAExtended, 8, 143, 131, 0, 0, 0, 4, 3, [{Bedrock::SEGMENTRegsRegClassID}], 0, 0, [{0}], [{Bedrock::NoRegister}], EANoUpdate, 0, 0, [{0}], EANoUpdate>;

def : BedrockEAEncoding<"EA", "BASEPOSTINC", 10, EAExtended, 8, 135, 132, 0, 0, 0, 0, 0, [{0}], 3, 4, [{Bedrock::GENERALRegsRegClassID}], [{Bedrock::NoRegister}], EAPostIncrement, 0, 0, [{0}], EANoUpdate>;

def : BedrockEAEncoding<"EA", "BASEPREDEC", 11, EAExtended, 8, 135, 133, 0, 0, 0, 0, 0, [{0}], 3, 4, [{Bedrock::GENERALRegsRegClassID}], [{Bedrock::NoRegister}], EAPreDecrement, 0, 0, [{0}], EANoUpdate>;

def : BedrockEAEncoding<"EA", "SEGIDXPOSTINC", 12, EAExtended, 16, 36608, 32768, 0, 0, 0, 12, 3, [{Bedrock::SEGMENTRegsRegClassID}], 4, 4, [{Bedrock::GENERALRegsRegClassID}], [{Bedrock::NoRegister}], EANoUpdate, 0, 4, [{Bedrock::GENERALRegsRegClassID}], EAPostIncrement>;

def : BedrockEAEncoding<"EA", "SEGIDXPREDEC", 13, EAExtended, 16, 36608, 33024, 0, 0, 0, 12, 3, [{Bedrock::SEGMENTRegsRegClassID}], 4, 4, [{Bedrock::GENERALRegsRegClassID}], [{Bedrock::NoRegister}], EANoUpdate, 0, 4, [{Bedrock::GENERALRegsRegClassID}], EAPreDecrement>;

def : BedrockEAEncoding<"EA", "SEGIDX", 14, EAExtended, 16, 36608, 33280, 0, 0, 0, 12, 3, [{Bedrock::SEGMENTRegsRegClassID}], 4, 4, [{Bedrock::GENERALRegsRegClassID}], [{Bedrock::NoRegister}], EANoUpdate, 0, 4, [{Bedrock::GENERALRegsRegClassID}], EANoUpdate>;

def : BedrockEAEncoding<"EA", "SEGBASEPOSTINC", 15, EAExtended, 16, 36623, 34816, 0, 0, 0, 12, 3, [{Bedrock::SEGMENTRegsRegClassID}], 4, 4, [{Bedrock::GENERALRegsRegClassID}], [{Bedrock::NoRegister}], EAPostIncrement, 0, 0, [{0}], EANoUpdate>;

def : BedrockEAEncoding<"EA", "SEGBASEPREDEC", 16, EAExtended, 16, 36623, 34817, 0, 0, 0, 12, 3, [{Bedrock::SEGMENTRegsRegClassID}], 4, 4, [{Bedrock::GENERALRegsRegClassID}], [{Bedrock::NoRegister}], EAPreDecrement, 0, 0, [{0}], EANoUpdate>;

def : BedrockEAEncoding<"EA", "SEGZEROIDXPOSTINC", 17, EAExtended, 16, 36848, 35072, 0, 0, 0, 12, 3, [{Bedrock::SEGMENTRegsRegClassID}], 0, 0, [{0}], [{Bedrock::NoRegister}], EANoUpdate, 0, 4, [{Bedrock::GENERALRegsRegClassID}], EAPostIncrement>;

def : BedrockEAEncoding<"EA", "SEGZEROIDXPREDEC", 18, EAExtended, 16, 36848, 35088, 0, 0, 0, 12, 3, [{Bedrock::SEGMENTRegsRegClassID}], 0, 0, [{0}], [{Bedrock::NoRegister}], EANoUpdate, 0, 4, [{Bedrock::GENERALRegsRegClassID}], EAPreDecrement>;

def : BedrockEAEncoding<"EA", "SEGZEROIDX", 19, EAExtended, 16, 36848, 35104, 0, 0, 0, 12, 3, [{Bedrock::SEGMENTRegsRegClassID}], 0, 0, [{0}], [{Bedrock::NoRegister}], EANoUpdate, 0, 4, [{Bedrock::GENERALRegsRegClassID}], EANoUpdate>;

def : BedrockEAEncoding<"EA", "SPIDXPOSTINC", 20, EAExtended, 16, 65520, 35328, 0, 0, 0, 0, 0, [{0}], 0, 0, [{0}], [{Bedrock::SP}], EANoUpdate, 0, 4, [{Bedrock::GENERALRegsRegClassID}], EAPostIncrement>;

def : BedrockEAEncoding<"EA", "SPIDXPREDEC", 21, EAExtended, 16, 65520, 35344, 0, 0, 0, 0, 0, [{0}], 0, 0, [{0}], [{Bedrock::SP}], EANoUpdate, 0, 4, [{Bedrock::GENERALRegsRegClassID}], EAPreDecrement>;

def : BedrockEAEncoding<"EA", "SPIDX", 22, EAExtended, 16, 65520, 35360, 0, 0, 0, 0, 0, [{0}], 0, 0, [{0}], [{Bedrock::SP}], EANoUpdate, 0, 4, [{Bedrock::GENERALRegsRegClassID}], EANoUpdate>;

def : BedrockEAEncoding<"EA", "PCIDXPOSTINC", 23, EAExtended, 16, 65520, 35584, 0, 0, 0, 0, 0, [{0}], 0, 0, [{0}], [{Bedrock::PC}], EANoUpdate, 0, 4, [{Bedrock::GENERALRegsRegClassID}], EAPostIncrement>;

def : BedrockEAEncoding<"EA", "PCIDXPREDEC", 24, EAExtended, 16, 65520, 35600, 0, 0, 0, 0, 0, [{0}], 0, 0, [{0}], [{Bedrock::PC}], EANoUpdate, 0, 4, [{Bedrock::GENERALRegsRegClassID}], EAPreDecrement>;

def : BedrockEAEncoding<"EA", "PCIDX", 25, EAExtended, 16, 65520, 35616, 0, 0, 0, 0, 0, [{0}], 0, 0, [{0}], [{Bedrock::PC}], EANoUpdate, 0, 4, [{Bedrock::GENERALRegsRegClassID}], EANoUpdate>;

def : BedrockEAEncoding<"FEA", "IMM", 0, EAFloatImmediate, 7, 127, 30, 0, 32, 0, 0, 0, [{0}], 0, 0, [{0}], [{Bedrock::NoRegister}], EANoUpdate, 0, 0, [{0}], EANoUpdate>;

def : BedrockEAEncoding<"FEA", "IMM", 0, EAFloatImmediate, 7, 127, 31, 0, 64, 0, 0, 0, [{0}], 0, 0, [{0}], [{Bedrock::NoRegister}], EANoUpdate, 0, 0, [{0}], EANoUpdate>;

def : BedrockEAEncoding<"FEA", "GPR", 1, EAMemory, 7, 112, 0, 0, 0, 0, 0, 0, [{0}], 0, 4, [{Bedrock::GENERALRegsRegClassID}], [{Bedrock::NoRegister}], EANoUpdate, 0, 0, [{0}], EANoUpdate>;

def : BedrockEAEncoding<"FEA", "GPRDISP", 2, EAMemory, 7, 67, 64, 0, 8, 1, 0, 0, [{0}], 2, 4, [{Bedrock::GENERALRegsRegClassID}], [{Bedrock::NoRegister}], EANoUpdate, 0, 0, [{0}], EANoUpdate>;

def : BedrockEAEncoding<"FEA", "GPRDISP", 2, EAMemory, 7, 67, 65, 0, 16, 1, 0, 0, [{0}], 2, 4, [{Bedrock::GENERALRegsRegClassID}], [{Bedrock::NoRegister}], EANoUpdate, 0, 0, [{0}], EANoUpdate>;

def : BedrockEAEncoding<"FEA", "GPRDISP", 2, EAMemory, 7, 67, 66, 0, 32, 1, 0, 0, [{0}], 2, 4, [{Bedrock::GENERALRegsRegClassID}], [{Bedrock::NoRegister}], EANoUpdate, 0, 0, [{0}], EANoUpdate>;

def : BedrockEAEncoding<"FEA", "GPRDISP", 2, EAMemory, 7, 67, 67, 0, 64, 0, 0, 0, [{0}], 2, 4, [{Bedrock::GENERALRegsRegClassID}], [{Bedrock::NoRegister}], EANoUpdate, 0, 0, [{0}], EANoUpdate>;

def : BedrockEAEncoding<"FEA", "SPDISP", 3, EAMemory, 7, 127, 16, 0, 8, 1, 0, 0, [{0}], 0, 0, [{0}], [{Bedrock::SP}], EANoUpdate, 0, 0, [{0}], EANoUpdate>;

def : BedrockEAEncoding<"FEA", "SPDISP", 3, EAMemory, 7, 127, 17, 0, 16, 1, 0, 0, [{0}], 0, 0, [{0}], [{Bedrock::SP}], EANoUpdate, 0, 0, [{0}], EANoUpdate>;

def : BedrockEAEncoding<"FEA", "SPDISP", 3, EAMemory, 7, 127, 18, 0, 32, 1, 0, 0, [{0}], 0, 0, [{0}], [{Bedrock::SP}], EANoUpdate, 0, 0, [{0}], EANoUpdate>;

def : BedrockEAEncoding<"FEA", "SPDISP", 3, EAMemory, 7, 127, 19, 0, 64, 0, 0, 0, [{0}], 0, 0, [{0}], [{Bedrock::SP}], EANoUpdate, 0, 0, [{0}], EANoUpdate>;

def : BedrockEAEncoding<"FEA", "PCDISP", 4, EAMemory, 7, 127, 20, 0, 8, 1, 0, 0, [{0}], 0, 0, [{0}], [{Bedrock::PC}], EANoUpdate, 0, 0, [{0}], EANoUpdate>;

def : BedrockEAEncoding<"FEA", "PCDISP", 4, EAMemory, 7, 127, 21, 0, 16, 1, 0, 0, [{0}], 0, 0, [{0}], [{Bedrock::PC}], EANoUpdate, 0, 0, [{0}], EANoUpdate>;

def : BedrockEAEncoding<"FEA", "PCDISP", 4, EAMemory, 7, 127, 22, 0, 32, 1, 0, 0, [{0}], 0, 0, [{0}], [{Bedrock::PC}], EANoUpdate, 0, 0, [{0}], EANoUpdate>;

def : BedrockEAEncoding<"FEA", "PCDISP", 4, EAMemory, 7, 127, 23, 0, 64, 0, 0, 0, [{0}], 0, 0, [{0}], [{Bedrock::PC}], EANoUpdate, 0, 0, [{0}], EANoUpdate>;

def : BedrockEAEncoding<"FEA", "ABS", 5, EAMemory, 7, 127, 26, 0, 32, 1, 0, 0, [{0}], 0, 0, [{0}], [{Bedrock::NoRegister}], EANoUpdate, 0, 0, [{0}], EANoUpdate>;

def : BedrockEAEncoding<"FEA", "ABS", 5, EAMemory, 7, 127, 27, 0, 64, 0, 0, 0, [{0}], 0, 0, [{0}], [{Bedrock::NoRegister}], EANoUpdate, 0, 0, [{0}], EANoUpdate>;

def : BedrockEAEncoding<"FEA", "EXT", 6, EAEscape, 7, 127, 48, 1, 8, 1, 0, 0, [{0}], 0, 0, [{0}], [{Bedrock::NoRegister}], EANoUpdate, 0, 0, [{0}], EANoUpdate>;

def : BedrockEAEncoding<"FEA", "EXT", 6, EAEscape, 7, 127, 49, 1, 16, 1, 0, 0, [{0}], 0, 0, [{0}], [{Bedrock::NoRegister}], EANoUpdate, 0, 0, [{0}], EANoUpdate>;

def : BedrockEAEncoding<"FEA", "EXT", 6, EAEscape, 7, 127, 50, 1, 32, 1, 0, 0, [{0}], 0, 0, [{0}], [{Bedrock::NoRegister}], EANoUpdate, 0, 0, [{0}], EANoUpdate>;

def : BedrockEAEncoding<"FEA", "EXT", 6, EAEscape, 7, 127, 51, 1, 64, 0, 0, 0, [{0}], 0, 0, [{0}], [{Bedrock::NoRegister}], EANoUpdate, 0, 0, [{0}], EANoUpdate>;

def : BedrockEAEncoding<"FEA", "EXT", 6, EAEscape, 7, 127, 52, 1, 0, 0, 0, 0, [{0}], 0, 0, [{0}], [{Bedrock::NoRegister}], EANoUpdate, 0, 0, [{0}], EANoUpdate>;

def : BedrockEAEncoding<"FEA", "EXT", 6, EAEscape, 7, 127, 56, 2, 8, 1, 0, 0, [{0}], 0, 0, [{0}], [{Bedrock::NoRegister}], EANoUpdate, 0, 0, [{0}], EANoUpdate>;

def : BedrockEAEncoding<"FEA", "EXT", 6, EAEscape, 7, 127, 57, 2, 16, 1, 0, 0, [{0}], 0, 0, [{0}], [{Bedrock::NoRegister}], EANoUpdate, 0, 0, [{0}], EANoUpdate>;

def : BedrockEAEncoding<"FEA", "EXT", 6, EAEscape, 7, 127, 58, 2, 32, 1, 0, 0, [{0}], 0, 0, [{0}], [{Bedrock::NoRegister}], EANoUpdate, 0, 0, [{0}], EANoUpdate>;

def : BedrockEAEncoding<"FEA", "EXT", 6, EAEscape, 7, 127, 59, 2, 64, 0, 0, 0, [{0}], 0, 0, [{0}], [{Bedrock::NoRegister}], EANoUpdate, 0, 0, [{0}], EANoUpdate>;

def : BedrockEAEncoding<"FEA", "EXT", 6, EAEscape, 7, 127, 60, 2, 0, 0, 0, 0, [{0}], 0, 0, [{0}], [{Bedrock::NoRegister}], EANoUpdate, 0, 0, [{0}], EANoUpdate>;

def : BedrockEAEncoding<"FEA", "SEGBASE", 7, EAExtended, 8, 128, 0, 0, 0, 0, 4, 3, [{Bedrock::SEGMENTRegsRegClassID}], 0, 4, [{Bedrock::GENERALRegsRegClassID}], [{Bedrock::NoRegister}], EANoUpdate, 0, 0, [{0}], EANoUpdate>;

def : BedrockEAEncoding<"FEA", "SEGZERO", 8, EAExtended, 8, 143, 131, 0, 0, 0, 4, 3, [{Bedrock::SEGMENTRegsRegClassID}], 0, 0, [{0}], [{Bedrock::NoRegister}], EANoUpdate, 0, 0, [{0}], EANoUpdate>;

def : BedrockEAEncoding<"FEA", "BASEPOSTINC", 9, EAExtended, 8, 135, 132, 0, 0, 0, 0, 0, [{0}], 3, 4, [{Bedrock::GENERALRegsRegClassID}], [{Bedrock::NoRegister}], EAPostIncrement, 0, 0, [{0}], EANoUpdate>;

def : BedrockEAEncoding<"FEA", "BASEPREDEC", 10, EAExtended, 8, 135, 133, 0, 0, 0, 0, 0, [{0}], 3, 4, [{Bedrock::GENERALRegsRegClassID}], [{Bedrock::NoRegister}], EAPreDecrement, 0, 0, [{0}], EANoUpdate>;

def : BedrockEAEncoding<"FEA", "SEGIDXPOSTINC", 11, EAExtended, 16, 36608, 32768, 0, 0, 0, 12, 3, [{Bedrock::SEGMENTRegsRegClassID}], 4, 4, [{Bedrock::GENERALRegsRegClassID}], [{Bedrock::NoRegister}], EANoUpdate, 0, 4, [{Bedrock::GENERALRegsRegClassID}], EAPostIncrement>;

def : BedrockEAEncoding<"FEA", "SEGIDXPREDEC", 12, EAExtended, 16, 36608, 33024, 0, 0, 0, 12, 3, [{Bedrock::SEGMENTRegsRegClassID}], 4, 4, [{Bedrock::GENERALRegsRegClassID}], [{Bedrock::NoRegister}], EANoUpdate, 0, 4, [{Bedrock::GENERALRegsRegClassID}], EAPreDecrement>;

def : BedrockEAEncoding<"FEA", "SEGIDX", 13, EAExtended, 16, 36608, 33280, 0, 0, 0, 12, 3, [{Bedrock::SEGMENTRegsRegClassID}], 4, 4, [{Bedrock::GENERALRegsRegClassID}], [{Bedrock::NoRegister}], EANoUpdate, 0, 4, [{Bedrock::GENERALRegsRegClassID}], EANoUpdate>;

def : BedrockEAEncoding<"FEA", "SEGBASEPOSTINC", 14, EAExtended, 16, 36623, 34816, 0, 0, 0, 12, 3, [{Bedrock::SEGMENTRegsRegClassID}], 4, 4, [{Bedrock::GENERALRegsRegClassID}], [{Bedrock::NoRegister}], EAPostIncrement, 0, 0, [{0}], EANoUpdate>;

def : BedrockEAEncoding<"FEA", "SEGBASEPREDEC", 15, EAExtended, 16, 36623, 34817, 0, 0, 0, 12, 3, [{Bedrock::SEGMENTRegsRegClassID}], 4, 4, [{Bedrock::GENERALRegsRegClassID}], [{Bedrock::NoRegister}], EAPreDecrement, 0, 0, [{0}], EANoUpdate>;

def : BedrockEAEncoding<"FEA", "SEGZEROIDXPOSTINC", 16, EAExtended, 16, 36848, 35072, 0, 0, 0, 12, 3, [{Bedrock::SEGMENTRegsRegClassID}], 0, 0, [{0}], [{Bedrock::NoRegister}], EANoUpdate, 0, 4, [{Bedrock::GENERALRegsRegClassID}], EAPostIncrement>;

def : BedrockEAEncoding<"FEA", "SEGZEROIDXPREDEC", 17, EAExtended, 16, 36848, 35088, 0, 0, 0, 12, 3, [{Bedrock::SEGMENTRegsRegClassID}], 0, 0, [{0}], [{Bedrock::NoRegister}], EANoUpdate, 0, 4, [{Bedrock::GENERALRegsRegClassID}], EAPreDecrement>;

def : BedrockEAEncoding<"FEA", "SEGZEROIDX", 18, EAExtended, 16, 36848, 35104, 0, 0, 0, 12, 3, [{Bedrock::SEGMENTRegsRegClassID}], 0, 0, [{0}], [{Bedrock::NoRegister}], EANoUpdate, 0, 4, [{Bedrock::GENERALRegsRegClassID}], EANoUpdate>;

def : BedrockEAEncoding<"FEA", "SPIDXPOSTINC", 19, EAExtended, 16, 65520, 35328, 0, 0, 0, 0, 0, [{0}], 0, 0, [{0}], [{Bedrock::SP}], EANoUpdate, 0, 4, [{Bedrock::GENERALRegsRegClassID}], EAPostIncrement>;

def : BedrockEAEncoding<"FEA", "SPIDXPREDEC", 20, EAExtended, 16, 65520, 35344, 0, 0, 0, 0, 0, [{0}], 0, 0, [{0}], [{Bedrock::SP}], EANoUpdate, 0, 4, [{Bedrock::GENERALRegsRegClassID}], EAPreDecrement>;

def : BedrockEAEncoding<"FEA", "SPIDX", 21, EAExtended, 16, 65520, 35360, 0, 0, 0, 0, 0, [{0}], 0, 0, [{0}], [{Bedrock::SP}], EANoUpdate, 0, 4, [{Bedrock::GENERALRegsRegClassID}], EANoUpdate>;

def : BedrockEAEncoding<"FEA", "PCIDXPOSTINC", 22, EAExtended, 16, 65520, 35584, 0, 0, 0, 0, 0, [{0}], 0, 0, [{0}], [{Bedrock::PC}], EANoUpdate, 0, 4, [{Bedrock::GENERALRegsRegClassID}], EAPostIncrement>;

def : BedrockEAEncoding<"FEA", "PCIDXPREDEC", 23, EAExtended, 16, 65520, 35600, 0, 0, 0, 0, 0, [{0}], 0, 0, [{0}], [{Bedrock::PC}], EANoUpdate, 0, 4, [{Bedrock::GENERALRegsRegClassID}], EAPreDecrement>;

def : BedrockEAEncoding<"FEA", "PCIDX", 24, EAExtended, 16, 65520, 35616, 0, 0, 0, 0, 0, [{0}], 0, 0, [{0}], [{Bedrock::PC}], EANoUpdate, 0, 4, [{Bedrock::GENERALRegsRegClassID}], EANoUpdate>;

def : BedrockEAEncoding<"VEA", "GPR", 0, EAMemory, 7, 112, 0, 0, 0, 0, 0, 0, [{0}], 0, 4, [{Bedrock::GENERALRegsRegClassID}], [{Bedrock::NoRegister}], EANoUpdate, 0, 0, [{0}], EANoUpdate>;

def : BedrockEAEncoding<"VEA", "GPRDISP", 1, EAMemory, 7, 67, 64, 0, 8, 1, 0, 0, [{0}], 2, 4, [{Bedrock::GENERALRegsRegClassID}], [{Bedrock::NoRegister}], EANoUpdate, 0, 0, [{0}], EANoUpdate>;

def : BedrockEAEncoding<"VEA", "GPRDISP", 1, EAMemory, 7, 67, 65, 0, 16, 1, 0, 0, [{0}], 2, 4, [{Bedrock::GENERALRegsRegClassID}], [{Bedrock::NoRegister}], EANoUpdate, 0, 0, [{0}], EANoUpdate>;

def : BedrockEAEncoding<"VEA", "GPRDISP", 1, EAMemory, 7, 67, 66, 0, 32, 1, 0, 0, [{0}], 2, 4, [{Bedrock::GENERALRegsRegClassID}], [{Bedrock::NoRegister}], EANoUpdate, 0, 0, [{0}], EANoUpdate>;

def : BedrockEAEncoding<"VEA", "GPRDISP", 1, EAMemory, 7, 67, 67, 0, 64, 0, 0, 0, [{0}], 2, 4, [{Bedrock::GENERALRegsRegClassID}], [{Bedrock::NoRegister}], EANoUpdate, 0, 0, [{0}], EANoUpdate>;

def : BedrockEAEncoding<"VEA", "SPDISP", 2, EAMemory, 7, 127, 16, 0, 8, 1, 0, 0, [{0}], 0, 0, [{0}], [{Bedrock::SP}], EANoUpdate, 0, 0, [{0}], EANoUpdate>;

def : BedrockEAEncoding<"VEA", "SPDISP", 2, EAMemory, 7, 127, 17, 0, 16, 1, 0, 0, [{0}], 0, 0, [{0}], [{Bedrock::SP}], EANoUpdate, 0, 0, [{0}], EANoUpdate>;

def : BedrockEAEncoding<"VEA", "SPDISP", 2, EAMemory, 7, 127, 18, 0, 32, 1, 0, 0, [{0}], 0, 0, [{0}], [{Bedrock::SP}], EANoUpdate, 0, 0, [{0}], EANoUpdate>;

def : BedrockEAEncoding<"VEA", "SPDISP", 2, EAMemory, 7, 127, 19, 0, 64, 0, 0, 0, [{0}], 0, 0, [{0}], [{Bedrock::SP}], EANoUpdate, 0, 0, [{0}], EANoUpdate>;

def : BedrockEAEncoding<"VEA", "PCDISP", 3, EAMemory, 7, 127, 20, 0, 8, 1, 0, 0, [{0}], 0, 0, [{0}], [{Bedrock::PC}], EANoUpdate, 0, 0, [{0}], EANoUpdate>;

def : BedrockEAEncoding<"VEA", "PCDISP", 3, EAMemory, 7, 127, 21, 0, 16, 1, 0, 0, [{0}], 0, 0, [{0}], [{Bedrock::PC}], EANoUpdate, 0, 0, [{0}], EANoUpdate>;

def : BedrockEAEncoding<"VEA", "PCDISP", 3, EAMemory, 7, 127, 22, 0, 32, 1, 0, 0, [{0}], 0, 0, [{0}], [{Bedrock::PC}], EANoUpdate, 0, 0, [{0}], EANoUpdate>;

def : BedrockEAEncoding<"VEA", "PCDISP", 3, EAMemory, 7, 127, 23, 0, 64, 0, 0, 0, [{0}], 0, 0, [{0}], [{Bedrock::PC}], EANoUpdate, 0, 0, [{0}], EANoUpdate>;

def : BedrockEAEncoding<"VEA", "ABS", 4, EAMemory, 7, 127, 26, 0, 32, 1, 0, 0, [{0}], 0, 0, [{0}], [{Bedrock::NoRegister}], EANoUpdate, 0, 0, [{0}], EANoUpdate>;

def : BedrockEAEncoding<"VEA", "ABS", 4, EAMemory, 7, 127, 27, 0, 64, 0, 0, 0, [{0}], 0, 0, [{0}], [{Bedrock::NoRegister}], EANoUpdate, 0, 0, [{0}], EANoUpdate>;

def : BedrockEAEncoding<"VEA", "EXT", 5, EAEscape, 7, 127, 48, 1, 8, 1, 0, 0, [{0}], 0, 0, [{0}], [{Bedrock::NoRegister}], EANoUpdate, 0, 0, [{0}], EANoUpdate>;

def : BedrockEAEncoding<"VEA", "EXT", 5, EAEscape, 7, 127, 49, 1, 16, 1, 0, 0, [{0}], 0, 0, [{0}], [{Bedrock::NoRegister}], EANoUpdate, 0, 0, [{0}], EANoUpdate>;

def : BedrockEAEncoding<"VEA", "EXT", 5, EAEscape, 7, 127, 50, 1, 32, 1, 0, 0, [{0}], 0, 0, [{0}], [{Bedrock::NoRegister}], EANoUpdate, 0, 0, [{0}], EANoUpdate>;

def : BedrockEAEncoding<"VEA", "EXT", 5, EAEscape, 7, 127, 51, 1, 64, 0, 0, 0, [{0}], 0, 0, [{0}], [{Bedrock::NoRegister}], EANoUpdate, 0, 0, [{0}], EANoUpdate>;

def : BedrockEAEncoding<"VEA", "EXT", 5, EAEscape, 7, 127, 52, 1, 0, 0, 0, 0, [{0}], 0, 0, [{0}], [{Bedrock::NoRegister}], EANoUpdate, 0, 0, [{0}], EANoUpdate>;

def : BedrockEAEncoding<"VEA", "EXT", 5, EAEscape, 7, 127, 56, 2, 8, 1, 0, 0, [{0}], 0, 0, [{0}], [{Bedrock::NoRegister}], EANoUpdate, 0, 0, [{0}], EANoUpdate>;

def : BedrockEAEncoding<"VEA", "EXT", 5, EAEscape, 7, 127, 57, 2, 16, 1, 0, 0, [{0}], 0, 0, [{0}], [{Bedrock::NoRegister}], EANoUpdate, 0, 0, [{0}], EANoUpdate>;

def : BedrockEAEncoding<"VEA", "EXT", 5, EAEscape, 7, 127, 58, 2, 32, 1, 0, 0, [{0}], 0, 0, [{0}], [{Bedrock::NoRegister}], EANoUpdate, 0, 0, [{0}], EANoUpdate>;

def : BedrockEAEncoding<"VEA", "EXT", 5, EAEscape, 7, 127, 59, 2, 64, 0, 0, 0, [{0}], 0, 0, [{0}], [{Bedrock::NoRegister}], EANoUpdate, 0, 0, [{0}], EANoUpdate>;

def : BedrockEAEncoding<"VEA", "EXT", 5, EAEscape, 7, 127, 60, 2, 0, 0, 0, 0, [{0}], 0, 0, [{0}], [{Bedrock::NoRegister}], EANoUpdate, 0, 0, [{0}], EANoUpdate>;

def : BedrockEAEncoding<"VEA", "BASEPOSTINC", 6, EAExtended, 8, 135, 132, 0, 0, 0, 0, 0, [{0}], 3, 4, [{Bedrock::GENERALRegsRegClassID}], [{Bedrock::NoRegister}], EAPostIncrement, 0, 0, [{0}], EANoUpdate>;

def : BedrockEAEncoding<"VEA", "BASEPREDEC", 7, EAExtended, 8, 135, 133, 0, 0, 0, 0, 0, [{0}], 3, 4, [{Bedrock::GENERALRegsRegClassID}], [{Bedrock::NoRegister}], EAPreDecrement, 0, 0, [{0}], EANoUpdate>;

def : BedrockEAEncoding<"VEA", "SEGIDXPOSTINC", 8, EAExtended, 16, 36608, 32768, 0, 0, 0, 12, 3, [{Bedrock::SEGMENTRegsRegClassID}], 4, 4, [{Bedrock::GENERALRegsRegClassID}], [{Bedrock::NoRegister}], EANoUpdate, 0, 4, [{Bedrock::GENERALRegsRegClassID}], EAPostIncrement>;

def : BedrockEAEncoding<"VEA", "SEGIDXPREDEC", 9, EAExtended, 16, 36608, 33024, 0, 0, 0, 12, 3, [{Bedrock::SEGMENTRegsRegClassID}], 4, 4, [{Bedrock::GENERALRegsRegClassID}], [{Bedrock::NoRegister}], EANoUpdate, 0, 4, [{Bedrock::GENERALRegsRegClassID}], EAPreDecrement>;

def : BedrockEAEncoding<"VEA", "SEGIDX", 10, EAExtended, 16, 36608, 33280, 0, 0, 0, 12, 3, [{Bedrock::SEGMENTRegsRegClassID}], 4, 4, [{Bedrock::GENERALRegsRegClassID}], [{Bedrock::NoRegister}], EANoUpdate, 0, 4, [{Bedrock::GENERALRegsRegClassID}], EANoUpdate>;

def : BedrockEAEncoding<"VEA", "SEGBASEPOSTINC", 11, EAExtended, 16, 36623, 34816, 0, 0, 0, 12, 3, [{Bedrock::SEGMENTRegsRegClassID}], 4, 4, [{Bedrock::GENERALRegsRegClassID}], [{Bedrock::NoRegister}], EAPostIncrement, 0, 0, [{0}], EANoUpdate>;

def : BedrockEAEncoding<"VEA", "SEGBASEPREDEC", 12, EAExtended, 16, 36623, 34817, 0, 0, 0, 12, 3, [{Bedrock::SEGMENTRegsRegClassID}], 4, 4, [{Bedrock::GENERALRegsRegClassID}], [{Bedrock::NoRegister}], EAPreDecrement, 0, 0, [{0}], EANoUpdate>;

def : BedrockEAEncoding<"VEA", "SEGZEROIDXPOSTINC", 13, EAExtended, 16, 36848, 35072, 0, 0, 0, 12, 3, [{Bedrock::SEGMENTRegsRegClassID}], 0, 0, [{0}], [{Bedrock::NoRegister}], EANoUpdate, 0, 4, [{Bedrock::GENERALRegsRegClassID}], EAPostIncrement>;

def : BedrockEAEncoding<"VEA", "SEGZEROIDXPREDEC", 14, EAExtended, 16, 36848, 35088, 0, 0, 0, 12, 3, [{Bedrock::SEGMENTRegsRegClassID}], 0, 0, [{0}], [{Bedrock::NoRegister}], EANoUpdate, 0, 4, [{Bedrock::GENERALRegsRegClassID}], EAPreDecrement>;

def : BedrockEAEncoding<"VEA", "SEGZEROIDX", 15, EAExtended, 16, 36848, 35104, 0, 0, 0, 12, 3, [{Bedrock::SEGMENTRegsRegClassID}], 0, 0, [{0}], [{Bedrock::NoRegister}], EANoUpdate, 0, 4, [{Bedrock::GENERALRegsRegClassID}], EANoUpdate>;

def : BedrockEAEncoding<"VEA", "SPIDXPOSTINC", 16, EAExtended, 16, 65520, 35328, 0, 0, 0, 0, 0, [{0}], 0, 0, [{0}], [{Bedrock::SP}], EANoUpdate, 0, 4, [{Bedrock::GENERALRegsRegClassID}], EAPostIncrement>;

def : BedrockEAEncoding<"VEA", "SPIDXPREDEC", 17, EAExtended, 16, 65520, 35344, 0, 0, 0, 0, 0, [{0}], 0, 0, [{0}], [{Bedrock::SP}], EANoUpdate, 0, 4, [{Bedrock::GENERALRegsRegClassID}], EAPreDecrement>;

def : BedrockEAEncoding<"VEA", "SPIDX", 18, EAExtended, 16, 65520, 35360, 0, 0, 0, 0, 0, [{0}], 0, 0, [{0}], [{Bedrock::SP}], EANoUpdate, 0, 4, [{Bedrock::GENERALRegsRegClassID}], EANoUpdate>;

def : BedrockEAEncoding<"VEA", "PCIDXPOSTINC", 19, EAExtended, 16, 65520, 35584, 0, 0, 0, 0, 0, [{0}], 0, 0, [{0}], [{Bedrock::PC}], EANoUpdate, 0, 4, [{Bedrock::GENERALRegsRegClassID}], EAPostIncrement>;

def : BedrockEAEncoding<"VEA", "PCIDXPREDEC", 20, EAExtended, 16, 65520, 35600, 0, 0, 0, 0, 0, [{0}], 0, 0, [{0}], [{Bedrock::PC}], EANoUpdate, 0, 4, [{Bedrock::GENERALRegsRegClassID}], EAPreDecrement>;

def : BedrockEAEncoding<"VEA", "PCIDX", 21, EAExtended, 16, 65520, 35616, 0, 0, 0, 0, 0, [{0}], 0, 0, [{0}], [{Bedrock::PC}], EANoUpdate, 0, 4, [{Bedrock::GENERALRegsRegClassID}], EANoUpdate>;
