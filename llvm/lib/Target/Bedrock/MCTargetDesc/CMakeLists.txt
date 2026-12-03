add_llvm_component_library(LLVMBedrockDesc
  BedrockAsmBackend.cpp
  BedrockBaseInfo.cpp
  BedrockInstPrinter.cpp
  BedrockMCAsmInfo.cpp
  BedrockMCCodeEmitter.cpp
  BedrockMCTargetDesc.cpp

  LINK_COMPONENTS
  BedrockInfo
  MC
  Support
  TargetParser

  ADD_TO_COMPONENT
  Bedrock
  )
