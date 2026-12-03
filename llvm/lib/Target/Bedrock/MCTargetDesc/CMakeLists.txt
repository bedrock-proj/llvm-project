add_llvm_component_library(LLVMBedrockDesc
  BedrockMCTargetDesc.cpp

  LINK_COMPONENTS
  BedrockInfo
  MC
  Support

  ADD_TO_COMPONENT
  Bedrock
  )
