// Each extension has an option of its own.
// RUN: %clang --target=bedrock-unknown-elf -### -c %s 2>&1 | FileCheck %s --check-prefix=NONE
// RUN: %clang --target=bedrock-unknown-elf -### -c %s -mvector 2>&1 | FileCheck %s --check-prefix=VECTOR
// RUN: %clang --target=bedrock-unknown-elf -### -c %s -mvector -mno-vector 2>&1 | FileCheck %s --check-prefix=OFF
// RUN: not %clang --target=x86_64-linux-gnu -### -c %s -mvector 2>&1 | FileCheck %s --check-prefix=OTHER

// NONE-NOT: "-target-feature"
// VECTOR: "-target-feature" "+vector"
// OFF: "-target-feature" "-vector"
// OTHER: error: unsupported option '-mvector' for target 'x86_64-linux-gnu'

// RUN: %clang --target=bedrock-unknown-elf -E -dM -xc /dev/null | FileCheck %s --check-prefix=NO-MACRO
// RUN: %clang --target=bedrock-unknown-elf -E -dM -xc /dev/null -mvectorfp -mfptransa -mwait -mcfi | FileCheck %s --check-prefix=MACRO
// RUN: %clang --target=bedrock-unknown-elf -E -dM -xc /dev/null -mvectorfp -mno-vector | FileCheck %s --check-prefix=NO-MACRO

// NO-MACRO-NOT: #define __bedrock_{{vector|vectorfp|fptransa|wait|cfi}} 1
// MACRO-DAG: #define __bedrock_cfi 1
// MACRO-DAG: #define __bedrock_fptransa 1
// MACRO-DAG: #define __bedrock_vector 1
// MACRO-DAG: #define __bedrock_vectorfp 1
// MACRO-DAG: #define __bedrock_wait 1
