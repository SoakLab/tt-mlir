// RUN: ttmlir-opt -canonicalize -o %t %s
// RUN: FileCheck %s --input-file=%t
module {
  func.func @permute_composition(%arg0: tensor<1x2x3x4x5xbf16>) -> tensor<3x2x1x5x4xbf16> {
    // CHECK: "ttir.permute"
    // CHECK-SAME: permutation = array<i64: 2, 1, 0, 4, 3>
    // CHECK-NOT: "ttir.permute"
    %1 = "ttir.permute"(%arg0) <{permutation = array<i64: 2, 1, 4, 3, 0>}> : (tensor<1x2x3x4x5xbf16>) -> tensor<3x2x5x4x1xbf16>
    %3 = "ttir.permute"(%1) <{permutation = array<i64: 0, 1, 4, 2, 3>}> : (tensor<3x2x5x4x1xbf16>) -> tensor<3x2x1x5x4xbf16>
    return %3 : tensor<3x2x1x5x4xbf16>
  }

  func.func @permute_noop(%arg0: tensor<1x2x3x4x5xbf16>) -> tensor<1x2x3x4x5xbf16> {
    // CHECK-NOT: "ttir.permute"
    %1 = "ttir.permute"(%arg0) <{permutation = array<i64: 0, 1, 2, 3, 4>}> : (tensor<1x2x3x4x5xbf16>) -> tensor<1x2x3x4x5xbf16>
    return %1 : tensor<1x2x3x4x5xbf16>
  }

  // The axes of the reshape cannot be grouped, because the axis of size 1 at the
  // end of its input is left over.
  func.func @permute_reshape_permute_trailing_one(%arg0: tensor<1x6x4xf32>) -> tensor<1x4x6xf32> {
    // CHECK-LABEL: @permute_reshape_permute_trailing_one
    // CHECK: return %{{.*}} : tensor<1x4x6xf32>
    %0 = "ttir.permute"(%arg0) <{permutation = array<i64: 1, 2, 0>}> : (tensor<1x6x4xf32>) -> tensor<6x4x1xf32>
    %1 = "ttir.reshape"(%0) <{shape = [1 : i32, 6 : i32, 4 : i32]}> : (tensor<6x4x1xf32>) -> tensor<1x6x4xf32>
    %2 = "ttir.permute"(%1) <{permutation = array<i64: 0, 2, 1>}> : (tensor<1x6x4xf32>) -> tensor<1x4x6xf32>
    return %2 : tensor<1x4x6xf32>
  }
}
