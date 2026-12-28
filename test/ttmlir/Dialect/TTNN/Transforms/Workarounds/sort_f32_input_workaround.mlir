// RUN: ttmlir-opt --ttcore-register-device --ttnn-layout --convert-ttir-to-ttnn --ttnn-workaround --canonicalize -o %t %s
// RUN: FileCheck %s --input-file=%t
// Test that f32 input to sort stays f32: in bf16, numbers that are close to each
// other would become equal and get the wrong indices.

module {
  func.func public @test_sort_f32_input(%arg0: tensor<1x10xf32>) -> (tensor<1x10xf32>, tensor<1x10xsi32>) {
    // CHECK-LABEL: func.func public @test_sort_f32_input
    // CHECK-NOT: bf16
    // CHECK: "ttnn.sort"
    // CHECK-SAME: <{descending = true, dim = 1 : si8, stable = false}>
    // CHECK-SAME: tensor<1x10xf32
    // CHECK-SAME: -> (tensor<1x10xf32
    // CHECK-SAME: tensor<1x10xui16
    // CHECK-NOT: bf16
    %values, %indices = "ttir.sort"(%arg0) <{descending = true, dim = 1 : si32, stable = false}> : (tensor<1x10xf32>) -> (tensor<1x10xf32>, tensor<1x10xsi32>)
    return %values, %indices : tensor<1x10xf32>, tensor<1x10xsi32>
  }
}
