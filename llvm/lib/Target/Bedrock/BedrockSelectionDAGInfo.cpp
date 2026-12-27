//===-- BedrockSelectionDAGInfo.cpp - Bedrock SelectionDAG nodes ----------===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//

#include "BedrockSelectionDAGInfo.h"
#include "llvm/CodeGen/SelectionDAG.h"

#define GET_SDNODE_DESC
#include "BedrockGenSDNodeInfo.inc"

using namespace llvm;

BedrockSelectionDAGInfo::BedrockSelectionDAGInfo()
    : SelectionDAGGenTargetInfo(BedrockGenSDNodeInfo) {}

BedrockSelectionDAGInfo::~BedrockSelectionDAGInfo() = default;

SDValue BedrockSelectionDAGInfo::EmitTargetCodeForMemcpy(
    SelectionDAG &DAG, const SDLoc &DL, SDValue Chain, SDValue Dst, SDValue Src,
    SDValue Size, Align Alignment, bool IsVolatile, bool AlwaysInline,
    MachinePointerInfo DstPtrInfo, MachinePointerInfo SrcPtrInfo) const {
  return DAG
      .getNode(BedrockISD::REP_COPY, DL,
               DAG.getVTList(MVT::i64, MVT::i64, MVT::i64, MVT::Other),
               {Chain, Size, Dst, Src})
      .getValue(3);
}

SDValue BedrockSelectionDAGInfo::EmitTargetCodeForMemset(
    SelectionDAG &DAG, const SDLoc &DL, SDValue Chain, SDValue Dst,
    SDValue Value, SDValue Size, Align Alignment, bool IsVolatile,
    bool AlwaysInline, MachinePointerInfo DstPtrInfo) const {
  return DAG
      .getNode(BedrockISD::REP_FILL, DL,
               DAG.getVTList(MVT::i64, MVT::i64, MVT::Other),
               {Chain, Size, Dst, DAG.getAnyExtOrTrunc(Value, DL, MVT::i32)})
      .getValue(2);
}
