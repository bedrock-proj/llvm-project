; RUN: opt -mtriple=bedrock -mattr=+vector -passes=loop-vectorize -pass-remarks=loop-vectorize -pass-remarks-missed=loop-vectorize -disable-output < %s 2>&1 | FileCheck %s

; Each iteration has 40 values at once, more than there are vector registers.
; CHECK-NOT: vectorized loop
; CHECK:     vectorization is not beneficial
; CHECK-NOT: vectorized loop

define void @many(ptr noalias %a, ptr noalias %b, i64 %n) {
entry:
  br label %loop

loop:
  %i = phi i64 [ 0, %entry ], [ %i.next, %loop ]
  %j0 = add i64 %i, 0
  %p0 = getelementptr i32, ptr %b, i64 %j0
  %x0 = load i32, ptr %p0
  %j1 = add i64 %i, 4096
  %p1 = getelementptr i32, ptr %b, i64 %j1
  %x1 = load i32, ptr %p1
  %j2 = add i64 %i, 8192
  %p2 = getelementptr i32, ptr %b, i64 %j2
  %x2 = load i32, ptr %p2
  %j3 = add i64 %i, 12288
  %p3 = getelementptr i32, ptr %b, i64 %j3
  %x3 = load i32, ptr %p3
  %j4 = add i64 %i, 16384
  %p4 = getelementptr i32, ptr %b, i64 %j4
  %x4 = load i32, ptr %p4
  %j5 = add i64 %i, 20480
  %p5 = getelementptr i32, ptr %b, i64 %j5
  %x5 = load i32, ptr %p5
  %j6 = add i64 %i, 24576
  %p6 = getelementptr i32, ptr %b, i64 %j6
  %x6 = load i32, ptr %p6
  %j7 = add i64 %i, 28672
  %p7 = getelementptr i32, ptr %b, i64 %j7
  %x7 = load i32, ptr %p7
  %j8 = add i64 %i, 32768
  %p8 = getelementptr i32, ptr %b, i64 %j8
  %x8 = load i32, ptr %p8
  %j9 = add i64 %i, 36864
  %p9 = getelementptr i32, ptr %b, i64 %j9
  %x9 = load i32, ptr %p9
  %j10 = add i64 %i, 40960
  %p10 = getelementptr i32, ptr %b, i64 %j10
  %x10 = load i32, ptr %p10
  %j11 = add i64 %i, 45056
  %p11 = getelementptr i32, ptr %b, i64 %j11
  %x11 = load i32, ptr %p11
  %j12 = add i64 %i, 49152
  %p12 = getelementptr i32, ptr %b, i64 %j12
  %x12 = load i32, ptr %p12
  %j13 = add i64 %i, 53248
  %p13 = getelementptr i32, ptr %b, i64 %j13
  %x13 = load i32, ptr %p13
  %j14 = add i64 %i, 57344
  %p14 = getelementptr i32, ptr %b, i64 %j14
  %x14 = load i32, ptr %p14
  %j15 = add i64 %i, 61440
  %p15 = getelementptr i32, ptr %b, i64 %j15
  %x15 = load i32, ptr %p15
  %j16 = add i64 %i, 65536
  %p16 = getelementptr i32, ptr %b, i64 %j16
  %x16 = load i32, ptr %p16
  %j17 = add i64 %i, 69632
  %p17 = getelementptr i32, ptr %b, i64 %j17
  %x17 = load i32, ptr %p17
  %j18 = add i64 %i, 73728
  %p18 = getelementptr i32, ptr %b, i64 %j18
  %x18 = load i32, ptr %p18
  %j19 = add i64 %i, 77824
  %p19 = getelementptr i32, ptr %b, i64 %j19
  %x19 = load i32, ptr %p19
  %j20 = add i64 %i, 81920
  %p20 = getelementptr i32, ptr %b, i64 %j20
  %x20 = load i32, ptr %p20
  %j21 = add i64 %i, 86016
  %p21 = getelementptr i32, ptr %b, i64 %j21
  %x21 = load i32, ptr %p21
  %j22 = add i64 %i, 90112
  %p22 = getelementptr i32, ptr %b, i64 %j22
  %x22 = load i32, ptr %p22
  %j23 = add i64 %i, 94208
  %p23 = getelementptr i32, ptr %b, i64 %j23
  %x23 = load i32, ptr %p23
  %j24 = add i64 %i, 98304
  %p24 = getelementptr i32, ptr %b, i64 %j24
  %x24 = load i32, ptr %p24
  %j25 = add i64 %i, 102400
  %p25 = getelementptr i32, ptr %b, i64 %j25
  %x25 = load i32, ptr %p25
  %j26 = add i64 %i, 106496
  %p26 = getelementptr i32, ptr %b, i64 %j26
  %x26 = load i32, ptr %p26
  %j27 = add i64 %i, 110592
  %p27 = getelementptr i32, ptr %b, i64 %j27
  %x27 = load i32, ptr %p27
  %j28 = add i64 %i, 114688
  %p28 = getelementptr i32, ptr %b, i64 %j28
  %x28 = load i32, ptr %p28
  %j29 = add i64 %i, 118784
  %p29 = getelementptr i32, ptr %b, i64 %j29
  %x29 = load i32, ptr %p29
  %j30 = add i64 %i, 122880
  %p30 = getelementptr i32, ptr %b, i64 %j30
  %x30 = load i32, ptr %p30
  %j31 = add i64 %i, 126976
  %p31 = getelementptr i32, ptr %b, i64 %j31
  %x31 = load i32, ptr %p31
  %j32 = add i64 %i, 131072
  %p32 = getelementptr i32, ptr %b, i64 %j32
  %x32 = load i32, ptr %p32
  %j33 = add i64 %i, 135168
  %p33 = getelementptr i32, ptr %b, i64 %j33
  %x33 = load i32, ptr %p33
  %j34 = add i64 %i, 139264
  %p34 = getelementptr i32, ptr %b, i64 %j34
  %x34 = load i32, ptr %p34
  %j35 = add i64 %i, 143360
  %p35 = getelementptr i32, ptr %b, i64 %j35
  %x35 = load i32, ptr %p35
  %j36 = add i64 %i, 147456
  %p36 = getelementptr i32, ptr %b, i64 %j36
  %x36 = load i32, ptr %p36
  %j37 = add i64 %i, 151552
  %p37 = getelementptr i32, ptr %b, i64 %j37
  %x37 = load i32, ptr %p37
  %j38 = add i64 %i, 155648
  %p38 = getelementptr i32, ptr %b, i64 %j38
  %x38 = load i32, ptr %p38
  %j39 = add i64 %i, 159744
  %p39 = getelementptr i32, ptr %b, i64 %j39
  %x39 = load i32, ptr %p39
  %y40 = mul i32 %x0, 3
  %y39 = xor i32 %y40, %x39
  %y38 = add i32 %y39, %x38
  %y37 = xor i32 %y38, %x37
  %y36 = add i32 %y37, %x36
  %y35 = xor i32 %y36, %x35
  %y34 = add i32 %y35, %x34
  %y33 = xor i32 %y34, %x33
  %y32 = add i32 %y33, %x32
  %y31 = xor i32 %y32, %x31
  %y30 = add i32 %y31, %x30
  %y29 = xor i32 %y30, %x29
  %y28 = add i32 %y29, %x28
  %y27 = xor i32 %y28, %x27
  %y26 = add i32 %y27, %x26
  %y25 = xor i32 %y26, %x25
  %y24 = add i32 %y25, %x24
  %y23 = xor i32 %y24, %x23
  %y22 = add i32 %y23, %x22
  %y21 = xor i32 %y22, %x21
  %y20 = add i32 %y21, %x20
  %y19 = xor i32 %y20, %x19
  %y18 = add i32 %y19, %x18
  %y17 = xor i32 %y18, %x17
  %y16 = add i32 %y17, %x16
  %y15 = xor i32 %y16, %x15
  %y14 = add i32 %y15, %x14
  %y13 = xor i32 %y14, %x13
  %y12 = add i32 %y13, %x12
  %y11 = xor i32 %y12, %x11
  %y10 = add i32 %y11, %x10
  %y9 = xor i32 %y10, %x9
  %y8 = add i32 %y9, %x8
  %y7 = xor i32 %y8, %x7
  %y6 = add i32 %y7, %x6
  %y5 = xor i32 %y6, %x5
  %y4 = add i32 %y5, %x4
  %y3 = xor i32 %y4, %x3
  %y2 = add i32 %y3, %x2
  %y1 = xor i32 %y2, %x1
  %y0 = add i32 %y1, %x0
  %q = getelementptr i32, ptr %a, i64 %i
  store i32 %y0, ptr %q
  %i.next = add nuw i64 %i, 1
  %done = icmp eq i64 %i.next, %n
  br i1 %done, label %exit, label %loop

exit:
  ret void
}
