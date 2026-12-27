# REQUIRES: bedrock-registered-target
# RUN: llvm-mc -triple=bedrock < %s | FileCheck %s --strict-whitespace

mov.l 3, r2
# CHECK: {{^	mov\.l	3, r2$}}
