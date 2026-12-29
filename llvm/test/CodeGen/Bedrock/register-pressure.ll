; RUN: llc -mtriple=bedrock-unknown-elf < %s | FileCheck %s

; The number of bytes that the loop passed is needed once, after the loop. So
; the loop does not count them beside its two addresses.
; CHECK-LABEL: count:
; CHECK: Inner Loop Header
; CHECK-DAG: mov.q [r1], [[MATCH:r[0-9]+]]
; CHECK-DAG: mov.q [r0], [[IN:r[0-9]+]]
; CHECK-NOT: add
; CHECK: cmpjne.q [[MATCH]], [[IN]],
; CHECK-COUNT-2: lea.q
; CHECK-NEXT: cmpjult.q r2, r0,
; CHECK: sub.q r3, r0

define i64 @count(ptr noundef %in, ptr noundef readonly captures(none) %match, ptr noundef readnone captures(address) %end) {
entry:
  %cmp19 = icmp ult ptr %in, %end
  br i1 %cmp19, label %while.body, label %while.end

while.body:
  %in.addr.021 = phi ptr [ %incdec.ptr, %cleanup ], [ %in, %entry ]
  %match.addr.020 = phi ptr [ %incdec.ptr1, %cleanup ], [ %match, %entry ]
  %0 = load i64, ptr %in.addr.021, align 8
  %1 = load i64, ptr %match.addr.020, align 8
  %tobool.not = icmp eq i64 %0, %1
  br i1 %tobool.not, label %cleanup, label %cleanup.thread

cleanup.thread:
  %xor = xor i64 %1, %0
  %sub.ptr.lhs.cast = ptrtoint ptr %in.addr.021 to i64
  %sub.ptr.rhs.cast = ptrtoint ptr %in to i64
  %sub.ptr.sub = sub i64 %sub.ptr.lhs.cast, %sub.ptr.rhs.cast
  %2 = tail call range(i64 0, 65) i64 @llvm.cttz.i64(i64 %xor, i1 true)
  %shr = lshr i64 %2, 3
  %add = add nsw i64 %sub.ptr.sub, %shr
  br label %cleanup5

cleanup:
  %incdec.ptr = getelementptr inbounds nuw i8, ptr %in.addr.021, i64 8
  %incdec.ptr1 = getelementptr inbounds nuw i8, ptr %match.addr.020, i64 8
  %cmp = icmp ult ptr %incdec.ptr, %end
  br i1 %cmp, label %while.body, label %while.end

while.end:
  %in.addr.0.lcssa = phi ptr [ %in, %entry ], [ %incdec.ptr, %cleanup ]
  %sub.ptr.lhs.cast2 = ptrtoint ptr %in.addr.0.lcssa to i64
  %sub.ptr.rhs.cast3 = ptrtoint ptr %in to i64
  %sub.ptr.sub4 = sub i64 %sub.ptr.lhs.cast2, %sub.ptr.rhs.cast3
  br label %cleanup5

cleanup5:
  %retval.2 = phi i64 [ %add, %cleanup.thread ], [ %sub.ptr.sub4, %while.end ]
  ret i64 %retval.2
}

; The sums take one element at a time, so an index does not wait on the stack
; for its three loads.
; CHECK-LABEL: costs:
; CHECK-NOT: [sp
; CHECK: ret
define void @costs(ptr noundef readonly captures(none) %v, ptr noundef readonly %len, ptr noundef writeonly captures(none) initializes((0, 12)) %out) {
entry:
  %0 = load i16, ptr %v, align 2
  %idxprom = zext i16 %0 to i64
  %arrayidx1 = getelementptr inbounds nuw [4 x i32], ptr %len, i64 %idxprom
  %1 = load i32, ptr %arrayidx1, align 4
  %arrayidx5 = getelementptr inbounds nuw i8, ptr %arrayidx1, i64 4
  %2 = load i32, ptr %arrayidx5, align 4
  %arrayidx9 = getelementptr inbounds nuw i8, ptr %arrayidx1, i64 8
  %3 = load i32, ptr %arrayidx9, align 4
  %arrayidx11 = getelementptr inbounds nuw i8, ptr %v, i64 2
  %4 = load i16, ptr %arrayidx11, align 2
  %idxprom12 = zext i16 %4 to i64
  %arrayidx13 = getelementptr inbounds nuw [4 x i32], ptr %len, i64 %idxprom12
  %5 = load i32, ptr %arrayidx13, align 4
  %add15 = add i32 %5, %1
  %arrayidx18 = getelementptr inbounds nuw i8, ptr %arrayidx13, i64 4
  %6 = load i32, ptr %arrayidx18, align 4
  %add19 = add i32 %6, %2
  %arrayidx22 = getelementptr inbounds nuw i8, ptr %arrayidx13, i64 8
  %7 = load i32, ptr %arrayidx22, align 4
  %add23 = add i32 %7, %3
  %arrayidx24 = getelementptr inbounds nuw i8, ptr %v, i64 4
  %8 = load i16, ptr %arrayidx24, align 2
  %idxprom25 = zext i16 %8 to i64
  %arrayidx26 = getelementptr inbounds nuw [4 x i32], ptr %len, i64 %idxprom25
  %9 = load i32, ptr %arrayidx26, align 4
  %add28 = add i32 %add15, %9
  %arrayidx31 = getelementptr inbounds nuw i8, ptr %arrayidx26, i64 4
  %10 = load i32, ptr %arrayidx31, align 4
  %add32 = add i32 %add19, %10
  %arrayidx35 = getelementptr inbounds nuw i8, ptr %arrayidx26, i64 8
  %11 = load i32, ptr %arrayidx35, align 4
  %add36 = add i32 %add23, %11
  %arrayidx37 = getelementptr inbounds nuw i8, ptr %v, i64 6
  %12 = load i16, ptr %arrayidx37, align 2
  %idxprom38 = zext i16 %12 to i64
  %arrayidx39 = getelementptr inbounds nuw [4 x i32], ptr %len, i64 %idxprom38
  %13 = load i32, ptr %arrayidx39, align 4
  %add41 = add i32 %add28, %13
  %arrayidx44 = getelementptr inbounds nuw i8, ptr %arrayidx39, i64 4
  %14 = load i32, ptr %arrayidx44, align 4
  %add45 = add i32 %add32, %14
  %arrayidx48 = getelementptr inbounds nuw i8, ptr %arrayidx39, i64 8
  %15 = load i32, ptr %arrayidx48, align 4
  %add49 = add i32 %add36, %15
  %arrayidx50 = getelementptr inbounds nuw i8, ptr %v, i64 8
  %16 = load i16, ptr %arrayidx50, align 2
  %idxprom51 = zext i16 %16 to i64
  %arrayidx52 = getelementptr inbounds nuw [4 x i32], ptr %len, i64 %idxprom51
  %17 = load i32, ptr %arrayidx52, align 4
  %add54 = add i32 %add41, %17
  %arrayidx57 = getelementptr inbounds nuw i8, ptr %arrayidx52, i64 4
  %18 = load i32, ptr %arrayidx57, align 4
  %add58 = add i32 %add45, %18
  %arrayidx61 = getelementptr inbounds nuw i8, ptr %arrayidx52, i64 8
  %19 = load i32, ptr %arrayidx61, align 4
  %add62 = add i32 %add49, %19
  %arrayidx63 = getelementptr inbounds nuw i8, ptr %v, i64 10
  %20 = load i16, ptr %arrayidx63, align 2
  %idxprom64 = zext i16 %20 to i64
  %arrayidx65 = getelementptr inbounds nuw [4 x i32], ptr %len, i64 %idxprom64
  %21 = load i32, ptr %arrayidx65, align 4
  %add67 = add i32 %add54, %21
  %arrayidx70 = getelementptr inbounds nuw i8, ptr %arrayidx65, i64 4
  %22 = load i32, ptr %arrayidx70, align 4
  %add71 = add i32 %add58, %22
  %arrayidx74 = getelementptr inbounds nuw i8, ptr %arrayidx65, i64 8
  %23 = load i32, ptr %arrayidx74, align 4
  %add75 = add i32 %add62, %23
  %arrayidx76 = getelementptr inbounds nuw i8, ptr %v, i64 12
  %24 = load i16, ptr %arrayidx76, align 2
  %idxprom77 = zext i16 %24 to i64
  %arrayidx78 = getelementptr inbounds nuw [4 x i32], ptr %len, i64 %idxprom77
  %25 = load i32, ptr %arrayidx78, align 4
  %add80 = add i32 %add67, %25
  %arrayidx83 = getelementptr inbounds nuw i8, ptr %arrayidx78, i64 4
  %26 = load i32, ptr %arrayidx83, align 4
  %add84 = add i32 %add71, %26
  %arrayidx87 = getelementptr inbounds nuw i8, ptr %arrayidx78, i64 8
  %27 = load i32, ptr %arrayidx87, align 4
  %add88 = add i32 %add75, %27
  %arrayidx89 = getelementptr inbounds nuw i8, ptr %v, i64 14
  %28 = load i16, ptr %arrayidx89, align 2
  %idxprom90 = zext i16 %28 to i64
  %arrayidx91 = getelementptr inbounds nuw [4 x i32], ptr %len, i64 %idxprom90
  %29 = load i32, ptr %arrayidx91, align 4
  %add93 = add i32 %add80, %29
  %arrayidx96 = getelementptr inbounds nuw i8, ptr %arrayidx91, i64 4
  %30 = load i32, ptr %arrayidx96, align 4
  %add97 = add i32 %add84, %30
  %arrayidx100 = getelementptr inbounds nuw i8, ptr %arrayidx91, i64 8
  %31 = load i32, ptr %arrayidx100, align 4
  %add101 = add i32 %add88, %31
  %arrayidx102 = getelementptr inbounds nuw i8, ptr %v, i64 16
  %32 = load i16, ptr %arrayidx102, align 2
  %idxprom103 = zext i16 %32 to i64
  %arrayidx104 = getelementptr inbounds nuw [4 x i32], ptr %len, i64 %idxprom103
  %33 = load i32, ptr %arrayidx104, align 4
  %add106 = add i32 %add93, %33
  %arrayidx109 = getelementptr inbounds nuw i8, ptr %arrayidx104, i64 4
  %34 = load i32, ptr %arrayidx109, align 4
  %add110 = add i32 %add97, %34
  %arrayidx113 = getelementptr inbounds nuw i8, ptr %arrayidx104, i64 8
  %35 = load i32, ptr %arrayidx113, align 4
  %add114 = add i32 %add101, %35
  %arrayidx115 = getelementptr inbounds nuw i8, ptr %v, i64 18
  %36 = load i16, ptr %arrayidx115, align 2
  %idxprom116 = zext i16 %36 to i64
  %arrayidx117 = getelementptr inbounds nuw [4 x i32], ptr %len, i64 %idxprom116
  %37 = load i32, ptr %arrayidx117, align 4
  %add119 = add i32 %add106, %37
  %arrayidx122 = getelementptr inbounds nuw i8, ptr %arrayidx117, i64 4
  %38 = load i32, ptr %arrayidx122, align 4
  %add123 = add i32 %add110, %38
  %arrayidx126 = getelementptr inbounds nuw i8, ptr %arrayidx117, i64 8
  %39 = load i32, ptr %arrayidx126, align 4
  %add127 = add i32 %add114, %39
  %arrayidx128 = getelementptr inbounds nuw i8, ptr %v, i64 20
  %40 = load i16, ptr %arrayidx128, align 2
  %idxprom129 = zext i16 %40 to i64
  %arrayidx130 = getelementptr inbounds nuw [4 x i32], ptr %len, i64 %idxprom129
  %41 = load i32, ptr %arrayidx130, align 4
  %add132 = add i32 %add119, %41
  %arrayidx135 = getelementptr inbounds nuw i8, ptr %arrayidx130, i64 4
  %42 = load i32, ptr %arrayidx135, align 4
  %add136 = add i32 %add123, %42
  %arrayidx139 = getelementptr inbounds nuw i8, ptr %arrayidx130, i64 8
  %43 = load i32, ptr %arrayidx139, align 4
  %add140 = add i32 %add127, %43
  %arrayidx141 = getelementptr inbounds nuw i8, ptr %v, i64 22
  %44 = load i16, ptr %arrayidx141, align 2
  %idxprom142 = zext i16 %44 to i64
  %arrayidx143 = getelementptr inbounds nuw [4 x i32], ptr %len, i64 %idxprom142
  %45 = load i32, ptr %arrayidx143, align 4
  %add145 = add i32 %add132, %45
  %arrayidx148 = getelementptr inbounds nuw i8, ptr %arrayidx143, i64 4
  %46 = load i32, ptr %arrayidx148, align 4
  %add149 = add i32 %add136, %46
  %arrayidx152 = getelementptr inbounds nuw i8, ptr %arrayidx143, i64 8
  %47 = load i32, ptr %arrayidx152, align 4
  %add153 = add i32 %add140, %47
  %arrayidx154 = getelementptr inbounds nuw i8, ptr %v, i64 24
  %48 = load i16, ptr %arrayidx154, align 2
  %idxprom155 = zext i16 %48 to i64
  %arrayidx156 = getelementptr inbounds nuw [4 x i32], ptr %len, i64 %idxprom155
  %49 = load i32, ptr %arrayidx156, align 4
  %add158 = add i32 %add145, %49
  %arrayidx161 = getelementptr inbounds nuw i8, ptr %arrayidx156, i64 4
  %50 = load i32, ptr %arrayidx161, align 4
  %add162 = add i32 %add149, %50
  %arrayidx165 = getelementptr inbounds nuw i8, ptr %arrayidx156, i64 8
  %51 = load i32, ptr %arrayidx165, align 4
  %add166 = add i32 %add153, %51
  %arrayidx167 = getelementptr inbounds nuw i8, ptr %v, i64 26
  %52 = load i16, ptr %arrayidx167, align 2
  %idxprom168 = zext i16 %52 to i64
  %arrayidx169 = getelementptr inbounds nuw [4 x i32], ptr %len, i64 %idxprom168
  %53 = load i32, ptr %arrayidx169, align 4
  %add171 = add i32 %add158, %53
  %arrayidx174 = getelementptr inbounds nuw i8, ptr %arrayidx169, i64 4
  %54 = load i32, ptr %arrayidx174, align 4
  %add175 = add i32 %add162, %54
  %arrayidx178 = getelementptr inbounds nuw i8, ptr %arrayidx169, i64 8
  %55 = load i32, ptr %arrayidx178, align 4
  %add179 = add i32 %add166, %55
  %arrayidx180 = getelementptr inbounds nuw i8, ptr %v, i64 28
  %56 = load i16, ptr %arrayidx180, align 2
  %idxprom181 = zext i16 %56 to i64
  %arrayidx182 = getelementptr inbounds nuw [4 x i32], ptr %len, i64 %idxprom181
  %57 = load i32, ptr %arrayidx182, align 4
  %add184 = add i32 %add171, %57
  %arrayidx187 = getelementptr inbounds nuw i8, ptr %arrayidx182, i64 4
  %58 = load i32, ptr %arrayidx187, align 4
  %add188 = add i32 %add175, %58
  %arrayidx191 = getelementptr inbounds nuw i8, ptr %arrayidx182, i64 8
  %59 = load i32, ptr %arrayidx191, align 4
  %add192 = add i32 %add179, %59
  %arrayidx193 = getelementptr inbounds nuw i8, ptr %v, i64 30
  %60 = load i16, ptr %arrayidx193, align 2
  %idxprom194 = zext i16 %60 to i64
  %arrayidx195 = getelementptr inbounds nuw [4 x i32], ptr %len, i64 %idxprom194
  %61 = load i32, ptr %arrayidx195, align 4
  %add197 = add i32 %add184, %61
  %arrayidx200 = getelementptr inbounds nuw i8, ptr %arrayidx195, i64 4
  %62 = load i32, ptr %arrayidx200, align 4
  %add201 = add i32 %add188, %62
  %arrayidx204 = getelementptr inbounds nuw i8, ptr %arrayidx195, i64 8
  %63 = load i32, ptr %arrayidx204, align 4
  %add205 = add i32 %add192, %63
  %arrayidx206 = getelementptr inbounds nuw i8, ptr %v, i64 32
  %64 = load i16, ptr %arrayidx206, align 2
  %idxprom207 = zext i16 %64 to i64
  %arrayidx208 = getelementptr inbounds nuw [4 x i32], ptr %len, i64 %idxprom207
  %65 = load i32, ptr %arrayidx208, align 4
  %add210 = add i32 %add197, %65
  %arrayidx213 = getelementptr inbounds nuw i8, ptr %arrayidx208, i64 4
  %66 = load i32, ptr %arrayidx213, align 4
  %add214 = add i32 %add201, %66
  %arrayidx217 = getelementptr inbounds nuw i8, ptr %arrayidx208, i64 8
  %67 = load i32, ptr %arrayidx217, align 4
  %add218 = add i32 %add205, %67
  %arrayidx219 = getelementptr inbounds nuw i8, ptr %v, i64 34
  %68 = load i16, ptr %arrayidx219, align 2
  %idxprom220 = zext i16 %68 to i64
  %arrayidx221 = getelementptr inbounds nuw [4 x i32], ptr %len, i64 %idxprom220
  %69 = load i32, ptr %arrayidx221, align 4
  %add223 = add i32 %add210, %69
  %arrayidx226 = getelementptr inbounds nuw i8, ptr %arrayidx221, i64 4
  %70 = load i32, ptr %arrayidx226, align 4
  %add227 = add i32 %add214, %70
  %arrayidx230 = getelementptr inbounds nuw i8, ptr %arrayidx221, i64 8
  %71 = load i32, ptr %arrayidx230, align 4
  %add231 = add i32 %add218, %71
  %arrayidx232 = getelementptr inbounds nuw i8, ptr %v, i64 36
  %72 = load i16, ptr %arrayidx232, align 2
  %idxprom233 = zext i16 %72 to i64
  %arrayidx234 = getelementptr inbounds nuw [4 x i32], ptr %len, i64 %idxprom233
  %73 = load i32, ptr %arrayidx234, align 4
  %add236 = add i32 %add223, %73
  %arrayidx239 = getelementptr inbounds nuw i8, ptr %arrayidx234, i64 4
  %74 = load i32, ptr %arrayidx239, align 4
  %add240 = add i32 %add227, %74
  %arrayidx243 = getelementptr inbounds nuw i8, ptr %arrayidx234, i64 8
  %75 = load i32, ptr %arrayidx243, align 4
  %add244 = add i32 %add231, %75
  %arrayidx245 = getelementptr inbounds nuw i8, ptr %v, i64 38
  %76 = load i16, ptr %arrayidx245, align 2
  %idxprom246 = zext i16 %76 to i64
  %arrayidx247 = getelementptr inbounds nuw [4 x i32], ptr %len, i64 %idxprom246
  %77 = load i32, ptr %arrayidx247, align 4
  %add249 = add i32 %add236, %77
  %arrayidx252 = getelementptr inbounds nuw i8, ptr %arrayidx247, i64 4
  %78 = load i32, ptr %arrayidx252, align 4
  %add253 = add i32 %add240, %78
  %arrayidx256 = getelementptr inbounds nuw i8, ptr %arrayidx247, i64 8
  %79 = load i32, ptr %arrayidx256, align 4
  %add257 = add i32 %add244, %79
  store i32 %add249, ptr %out, align 4
  %arrayidx259 = getelementptr inbounds nuw i8, ptr %out, i64 4
  store i32 %add253, ptr %arrayidx259, align 4
  %arrayidx260 = getelementptr inbounds nuw i8, ptr %out, i64 8
  store i32 %add257, ptr %arrayidx260, align 4
  ret void
}

declare i64 @llvm.cttz.i64(i64, i1 immarg)
