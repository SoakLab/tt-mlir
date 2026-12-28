// RUN: ttmlir-opt --ttcore-register-device --ttnn-layout --convert-ttir-to-ttnn --ttnn-workaround --canonicalize -o %t %s
// RUN: FileCheck %s --input-file=%t
// Test that f32 input to topk stays f32: in bf16, numbers that are close to each
// other would become equal and get the wrong indices.

module {
  func.func public @test_topk_f32_input_workaround(%arg0: tensor<2x3x32x128xf32>) -> (tensor<2x3x32x5xf32>, tensor<2x3x32x5xsi32>) {
    // CHECK-LABEL: func.func public @test_topk_f32_input_workaround
    // CHECK-NOT: bf16
    // CHECK: %[[VALUES:.*]], %[[INDICES:.*]] = "ttnn.topk"(%arg0)
    // CHECK-SAME: <{dim = -1 : si32, k = 5 : i32, largest = true, sorted = false}>
    // CHECK-SAME: tensor<2x3x32x128xf32
    // CHECK-SAME: -> (tensor<2x3x32x5xf32
    // CHECK-SAME: tensor<2x3x32x5xui16
    // CHECK: %{{[0-9]+}} = "ttnn.to_tensor_spec"(%[[INDICES]])
    // CHECK-SAME: tensor<2x3x32x5xui16
    // CHECK-SAME: -> tensor<2x3x32x5xsi32
    // CHECK-NOT: bf16
    %values, %indices = "ttir.topk"(%arg0) { k = 5 : i32 } : (tensor<2x3x32x128xf32>) -> (tensor<2x3x32x5xf32>, tensor<2x3x32x5xsi32>)
    return %values, %indices : tensor<2x3x32x5xf32>, tensor<2x3x32x5xsi32>
  }
}
