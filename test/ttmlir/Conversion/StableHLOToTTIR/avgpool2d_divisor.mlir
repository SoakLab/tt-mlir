// REQUIRES: stablehlo
// RUN: ttmlir-opt --stablehlo-to-ttir-pipeline -o %t %s
// RUN: FileCheck %s --input-file=%t

// JAX divides by a constant of floating point.
func.func @float_divisor(%arg0: tensor<1x9x9x4xf32>) -> tensor<1x5x5x4xf32> {
  // CHECK-LABEL: func.func @float_divisor
  // CHECK: %[[AVERAGE:[0-9]+]] = "ttir.avg_pool2d"(%arg0)
  // CHECK-NOT: "ttir.multiply"
  // CHECK-NOT: "ttir.div"
  // CHECK: return %[[AVERAGE]]
  %cst = stablehlo.constant dense<0.000000e+00> : tensor<f32>
  %0 = "stablehlo.reduce_window"(%arg0, %cst) <{padding = dense<[[0, 0], [1, 1], [1, 1], [0, 0]]> : tensor<4x2xi64>, window_dimensions = array<i64: 1, 3, 3, 1>, window_strides = array<i64: 1, 2, 2, 1>}> ({
  ^bb0(%arg1: tensor<f32>, %arg2: tensor<f32>):
    %5 = stablehlo.add %arg1, %arg2 : tensor<f32>
    stablehlo.return %5 : tensor<f32>
  }) : (tensor<1x9x9x4xf32>, tensor<f32>) -> tensor<1x5x5x4xf32>
  %nine = stablehlo.constant dense<9.000000e+00> : tensor<f32>
  %1 = stablehlo.broadcast_in_dim %nine, dims = [] : (tensor<f32>) -> tensor<1x5x5x4xf32>
  %2 = stablehlo.divide %0, %1 : tensor<1x5x5x4xf32>
  return %2 : tensor<1x5x5x4xf32>
}

// The sum has another use, so it must not turn into the average.
func.func @sum_has_two_uses(%arg0: tensor<1x9x9x4xf32>) -> (tensor<1x5x5x4xf32>, tensor<1x5x5x4xf32>) {
  // CHECK-LABEL: func.func @sum_has_two_uses
  // CHECK: %[[AVERAGE:[0-9]+]] = "ttir.avg_pool2d"(%arg0)
  // CHECK: %[[SUM:[0-9]+]] = "ttir.multiply"(%[[AVERAGE]]
  // CHECK: %[[QUOTIENT:[0-9]+]] = "ttir.div"(%[[SUM]]
  // CHECK: return %[[SUM]], %[[QUOTIENT]]
  %cst = stablehlo.constant dense<0.000000e+00> : tensor<f32>
  %0 = "stablehlo.reduce_window"(%arg0, %cst) <{padding = dense<[[0, 0], [1, 1], [1, 1], [0, 0]]> : tensor<4x2xi64>, window_dimensions = array<i64: 1, 3, 3, 1>, window_strides = array<i64: 1, 2, 2, 1>}> ({
  ^bb0(%arg1: tensor<f32>, %arg2: tensor<f32>):
    %5 = stablehlo.add %arg1, %arg2 : tensor<f32>
    stablehlo.return %5 : tensor<f32>
  }) : (tensor<1x9x9x4xf32>, tensor<f32>) -> tensor<1x5x5x4xf32>
  %nine = stablehlo.constant dense<9.000000e+00> : tensor<f32>
  %1 = stablehlo.broadcast_in_dim %nine, dims = [] : (tensor<f32>) -> tensor<1x5x5x4xf32>
  %2 = stablehlo.divide %0, %1 : tensor<1x5x5x4xf32>
  return %0, %2 : tensor<1x5x5x4xf32>, tensor<1x5x5x4xf32>
}
