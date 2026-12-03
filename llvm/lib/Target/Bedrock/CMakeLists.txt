add_llvm_component_group(Bedrock)

add_llvm_target(BedrockCodeGen
  BedrockTargetMachine.cpp

  LINK_COMPONENTS
  BedrockInfo
  Support

  ADD_TO_COMPONENT
  Bedrock
  )

add_subdirectory(TargetInfo)
add_subdirectory(MCTargetDesc)
