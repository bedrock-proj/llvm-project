// RUN: %clang --target=bedrock-unknown-elf -### -c %s 2>&1 \
// RUN:   | FileCheck %s --check-prefix=NO-ERRNO
// RUN: %clang --target=bedrock-unknown-elf -fmath-errno -### -c %s 2>&1 \
// RUN:   | FileCheck %s --check-prefix=ERRNO
// RUN: %clang --target=bedrock-linux-gnu -### -c %s 2>&1 \
// RUN:   | FileCheck %s --check-prefix=ERRNO
// RUN: %clang --target=riscv64-unknown-elf -### -c %s 2>&1 \
// RUN:   | FileCheck %s --check-prefix=ERRNO

// NO-ERRNO-NOT: "-fmath-errno"
// ERRNO: "-fmath-errno"
