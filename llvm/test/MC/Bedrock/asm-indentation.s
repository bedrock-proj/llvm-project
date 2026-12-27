# REQUIRES: bedrock-registered-target
# RUN: llvm-mc -triple=bedrock < %s | FileCheck %s --strict-whitespace

mov 3, r2
# CHECK: {{^	mov	3, r2$}}
