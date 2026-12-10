//===-- CFG.cpp - Implement CFG related methods ---------------------------===//
//
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
//
//===----------------------------------------------------------------------===//
//
// This file implements CFG functionality for the IR library.
//
//===----------------------------------------------------------------------===//

#include "llvm/IR/CFG.h"

using namespace llvm;

// Instead of always scanning the successors of the predecessor block, scan the
// predecessors of the successor when the number of predecessors is smaller than
// the number of successors. This can produce a large improvement in efficiency
// when the number of successors is large.
bool llvm::isPredecessorOf(const BasicBlock *Pred, const BasicBlock *Succ) {
  const Instruction *Terminator = Pred->getTerminator();
  if (Terminator == nullptr)
    return false;

  if (Succ->getNumUses() < Terminator->getNumSuccessors())
    return is_contained(Succ->users(), Terminator);

  return is_contained(successors(Terminator), Succ);
}
