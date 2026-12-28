// REQUIRES: stablehlo
// RUN: ttmlir-opt --stablehlo-to-ttir-pipeline -o %t %s
// RUN: FileCheck %s --input-file=%t
module @jit_eltwise_convert attributes {} {
  func.func public @test_convert(%arg0: tensor<2x4xf32>) -> tensor<2x4xbf16> {
    %0 = stablehlo.convert %arg0 : (tensor<2x4xf32>) -> tensor<2x4xbf16>
    // CHECK: = "ttir.typecast"
    // CHECK-SAME: (tensor<2x4xf32>) -> tensor<2x4xbf16>
    return %0 : tensor<2x4xbf16>
  }
}

module @jit_eltwise_add attributes {} {
  func.func public @test_add(%arg0: tensor<13x21x3xf32>, %arg1: tensor<13x21x3xf32>) -> tensor<13x21x3xf32> {
    %0 = stablehlo.convert %arg0 : tensor<13x21x3xf32>
    // CHECK: %[[ARG1:.*]] = "ttir.typecast"
    %1 = stablehlo.convert %arg1 : tensor<13x21x3xf32>
    // CHECK: %[[ARG2:.*]] = "ttir.typecast"
    %2 = stablehlo.add %0, %1 : tensor<13x21x3xf32>
    // CHECK: = "ttir.add"(%[[ARG1]], %[[ARG2]])
    return %2 : tensor<13x21x3xf32>
  }
}

module @jit_convert_fraction attributes {} {
  // The fraction of a number. The conversions must not fold to nothing.
  func.func public @test_fraction(%arg0: tensor<2x4xf32>) -> tensor<2x4xf32> {
    // CHECK-LABEL: func.func public @test_fraction
    // CHECK: %[[WHOLE:.*]] = "ttir.typecast"(%arg0)
    // CHECK-SAME: -> tensor<2x4xi64>
    // CHECK: %[[BACK:.*]] = "ttir.typecast"(%[[WHOLE]])
    // CHECK-SAME: -> tensor<2x4xf32>
    // CHECK: "ttir.subtract"(%arg0, %[[BACK]])
    %0 = stablehlo.convert %arg0 : (tensor<2x4xf32>) -> tensor<2x4xi64>
    %1 = stablehlo.convert %0 : (tensor<2x4xi64>) -> tensor<2x4xf32>
    %2 = stablehlo.subtract %arg0, %1 : tensor<2x4xf32>
    return %2 : tensor<2x4xf32>
  }

  func.func public @test_low_bits(%arg0: tensor<2x4xi32>) -> tensor<2x4xi32> {
    // CHECK-LABEL: func.func public @test_low_bits
    // CHECK: "ttir.typecast"
    // CHECK-SAME: -> tensor<2x4xui8>
    // CHECK: "ttir.typecast"
    // CHECK-SAME: -> tensor<2x4xi32>
    %0 = stablehlo.convert %arg0 : (tensor<2x4xi32>) -> tensor<2x4xui8>
    %1 = stablehlo.convert %0 : (tensor<2x4xui8>) -> tensor<2x4xi32>
    return %1 : tensor<2x4xi32>
  }
}

module @jit_convert_to_bool attributes {} {
  // 0.5 is true, so the values cannot just be taken as they are.
  func.func public @test_to_bool(%arg0: tensor<2x4xf32>) -> tensor<2x4xi1> {
    // CHECK-LABEL: func.func public @test_to_bool
    // CHECK: %[[ZEROS:.*]] = "ttir.zeros"
    // CHECK: "ttir.ne"(%arg0, %[[ZEROS]])
    %0 = stablehlo.convert %arg0 : (tensor<2x4xf32>) -> tensor<2x4xi1>
    return %0 : tensor<2x4xi1>
  }
}
