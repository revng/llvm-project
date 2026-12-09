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

// Instead of naively scanning the successors of the predecessor block, both the
// successors of the predecessor and the predecessors of the successor are
// scanned concurrently. This can have a large effect on the function runtime
// when the number of successors is large and the number of predecessors small.
bool llvm::isPredecessorOf(const BasicBlock *Pred, const BasicBlock *Succ) {
  const Instruction *Terminator = Pred->getTerminator();
  if (Terminator == nullptr)
    return false;

  auto Successors = successors(Pred);
  if (Pred == Succ)
    return is_contained(Successors, Succ);

  auto SuccessorIt = Successors.begin();
  auto SuccessorEnd = Successors.end();

  auto UserIt = Succ->user_begin();
  auto UserEnd = Succ->user_end();

  while (true) {
    if (SuccessorIt == SuccessorEnd)
      return false;
    if (*SuccessorIt == Succ)
      return true;
    ++SuccessorIt;

    if (UserIt == UserEnd)
      return false;
    if (*UserIt == Terminator)
      return true;
    ++UserIt;
  }
}
