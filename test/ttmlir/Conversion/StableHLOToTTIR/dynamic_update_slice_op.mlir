// REQUIRES: stablehlo
// RUN: ttmlir-opt --stablehlo-to-ttir-pipeline -o %t %s
// RUN: FileCheck %s --input-file=%t

// The operand around the update becomes slices, which are concatenated with it.
func.func @constant_starts(%arg0: tensor<3x40xf32>, %arg1: tensor<1x4xf32>) -> tensor<3x40xf32> {
  // CHECK-LABEL: func.func @constant_starts
  // CHECK: %[[LEFT:[0-9]+]] = "ttir.slice_static"(%arg0) <{begins = [1 : i32, 0 : i32], ends = [2 : i32, 3 : i32]
  // CHECK: %[[RIGHT:[0-9]+]] = "ttir.slice_static"(%arg0) <{begins = [1 : i32, 7 : i32], ends = [2 : i32, 40 : i32]
  // CHECK: %[[ROW:[0-9]+]] = "ttir.concat"(%[[LEFT]], %arg1, %[[RIGHT]]) <{dim = 1 : si32}>
  // CHECK: %[[ABOVE:[0-9]+]] = "ttir.slice_static"(%arg0) <{begins = [0 : i32, 0 : i32], ends = [1 : i32, 40 : i32]
  // CHECK: %[[BELOW:[0-9]+]] = "ttir.slice_static"(%arg0) <{begins = [2 : i32, 0 : i32], ends = [3 : i32, 40 : i32]
  // CHECK: "ttir.concat"(%[[ABOVE]], %[[ROW]], %[[BELOW]]) <{dim = 0 : si32}>
  %c1 = stablehlo.constant dense<1> : tensor<i32>
  %c3 = stablehlo.constant dense<3> : tensor<i32>
  %0 = stablehlo.dynamic_update_slice %arg0, %arg1, %c1, %c3 : (tensor<3x40xf32>, tensor<1x4xf32>, tensor<i32>, tensor<i32>) -> tensor<3x40xf32>
  return %0 : tensor<3x40xf32>
}

// Start indices that would put the update outside of the operand are clamped.
func.func @clamped_starts(%arg0: tensor<3x40xf32>, %arg1: tensor<3x4xf32>) -> tensor<3x40xf32> {
  // CHECK-LABEL: func.func @clamped_starts
  // CHECK: %[[LEFT:[0-9]+]] = "ttir.slice_static"(%arg0) <{begins = [0 : i32, 0 : i32], ends = [3 : i32, 36 : i32]
  // CHECK: %[[RESULT:[0-9]+]] = "ttir.concat"(%[[LEFT]], %arg1) <{dim = 1 : si32}>
  // CHECK: return %[[RESULT]]
  %c = stablehlo.constant dense<-2> : tensor<i32>
  %c100 = stablehlo.constant dense<100> : tensor<i32>
  %0 = stablehlo.dynamic_update_slice %arg0, %arg1, %c, %c100 : (tensor<3x40xf32>, tensor<3x4xf32>, tensor<i32>, tensor<i32>) -> tensor<3x40xf32>
  return %0 : tensor<3x40xf32>
}
