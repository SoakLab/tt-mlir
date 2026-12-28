// REQUIRES: stablehlo
// RUN: ttmlir-opt --stablehlo-to-ttir-pipeline -o %t %s
// RUN: FileCheck %s --input-file=%t
module @jit_eltwise_remainder attributes {} {
  func.func public @test_remainder(%arg0: tensor<32x32xf32>, %arg1: tensor<32x32xf32>) -> tensor<32x32xf32> {
    %0 = stablehlo.remainder %arg0, %arg1 : tensor<32x32xf32>
    // The result has the sign of the dividend. ttir.remainder gives it the sign
    // of the divisor.
    // CHECK-DAG: %[[LHS:[0-9]+]] = "ttir.abs"(%arg0)
    // CHECK-DAG: %[[RHS:[0-9]+]] = "ttir.abs"(%arg1)
    // CHECK: %[[REM:[0-9]+]] = "ttir.remainder"(%[[LHS]], %[[RHS]]){{.*}} -> tensor<32x32xf32>
    // CHECK: %[[NEG:[0-9]+]] = "ttir.neg"(%[[REM]])
    // CHECK: %[[CONDITION:[0-9]+]] = "ttir.lt"(%arg0, %{{[0-9]+}})
    // CHECK: %[[RESULT:[0-9]+]] = "ttir.where"(%[[CONDITION]], %[[NEG]], %[[REM]])
    // CHECK: return %[[RESULT]] : tensor<32x32xf32>
    return %0 : tensor<32x32xf32>
  }

  func.func public @test_remainder_unsigned(%arg0: tensor<32x32xui32>, %arg1: tensor<32x32xui32>) -> tensor<32x32xui32> {
    // CHECK-LABEL: func.func public @test_remainder_unsigned
    // CHECK: %[[REM:[0-9]+]] = "ttir.remainder"(%arg0, %arg1){{.*}} -> tensor<32x32xui32>
    // CHECK: return %[[REM]] : tensor<32x32xui32>
    %0 = stablehlo.remainder %arg0, %arg1 : tensor<32x32xui32>
    return %0 : tensor<32x32xui32>
  }
}
