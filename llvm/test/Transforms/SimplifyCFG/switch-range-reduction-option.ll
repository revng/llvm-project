; RUN: opt -S -passes=simplifycfg %s | FileCheck %s --check-prefix=REDUCE
; RUN: opt -S -passes='simplifycfg<reduce-switch-range>' %s | FileCheck %s --check-prefix=REDUCE
; RUN: opt -S -passes='simplifycfg<no-reduce-switch-range>' %s | FileCheck %s --check-prefix=KEEP
; RUN: opt -S -passes='simplifycfg<no-reduce-switch-range>,instcombine' %s | FileCheck %s --check-prefix=KEEP

; Range reduction is enabled by default, but clients may need to keep the
; original selector and case values. Distinct calls keep the switch from
; being replaced by other transformations.
;
; REDUCE-LABEL: define i32 @dispatch(
; REDUCE: [[OFFSET:%.*]] = sub i64 %address, 4096
; REDUCE-NEXT: [[RIGHT:%.*]] = lshr i64 [[OFFSET]], 3
; REDUCE-NEXT: [[LEFT:%.*]] = shl i64 [[OFFSET]], 61
; REDUCE-NEXT: [[ROT:%.*]] = or i64 [[RIGHT]], [[LEFT]]
; REDUCE-NEXT: switch i64 [[ROT]], label %default [
; REDUCE-NEXT: i64 0, label %case0
; REDUCE-NEXT: i64 1, label %case1
; REDUCE-NEXT: i64 2, label %case2
; REDUCE-NEXT: i64 3, label %case3
; REDUCE-NEXT: ]
;
; KEEP-LABEL: define i32 @dispatch(
; KEEP-NEXT: entry:
; KEEP-NEXT: switch i64 %address, label %default [
; KEEP-NEXT: i64 4096, label %case0
; KEEP-NEXT: i64 4104, label %case1
; KEEP-NEXT: i64 4112, label %case2
; KEEP-NEXT: i64 4120, label %case3
; KEEP-NEXT: ]

target datalayout = "e-m:e-p:64:64-i64:64-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"
declare i32 @action0()
declare i32 @action1()
declare i32 @action2()
declare i32 @action3()
declare i32 @action4()
define i32 @dispatch(i64 %address) {
entry:
  switch i64 %address, label %default [
    i64 4096, label %case0
    i64 4104, label %case1
    i64 4112, label %case2
    i64 4120, label %case3
  ]
case0:
  %r0 = call i32 @action0()
  ret i32 %r0
case1:
  %r1 = call i32 @action1()
  ret i32 %r1
case2:
  %r2 = call i32 @action2()
  ret i32 %r2
case3:
  %r3 = call i32 @action3()
  ret i32 %r3
default:
  %r4 = call i32 @action4()
  ret i32 %r4
}
