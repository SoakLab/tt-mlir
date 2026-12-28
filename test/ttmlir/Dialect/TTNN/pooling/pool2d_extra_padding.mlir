// RUN: ttmlir-opt --ttir-to-ttnn-backend-pipeline -o %t %s
// RUN: FileCheck %s --input-file=%t

// Padding of more than half the kernel becomes an operation of its own. It must
// never win a maximum, and it counts as zero in an average.

module {
  // CHECK-LABEL: func.func @max_pool
  func.func @max_pool(%arg0: tensor<1x31x31x32xf32>) -> tensor<1x16x16x32xf32> {
    // CHECK: "ttnn.pad"
    // CHECK-SAME: value = 0xFF800000 : f32
    // CHECK: "ttnn.max_pool2d"
    %0 = "ttir.max_pool2d"(%arg0) <{kernel = array<i32: 2, 2>, stride = array<i32: 2, 2>, dilation = array<i32: 1, 1>, padding = array<i32: 0, 0, 2, 2>, ceil_mode = false}> : (tensor<1x31x31x32xf32>) -> tensor<1x16x16x32xf32>
    return %0 : tensor<1x16x16x32xf32>
  }

  // CHECK-LABEL: func.func @avg_pool
  func.func @avg_pool(%arg0: tensor<1x31x31x32xf32>) -> tensor<1x16x16x32xf32> {
    // CHECK: "ttnn.pad"
    // CHECK-SAME: value = 0.000000e+00 : f32
    // CHECK: "ttnn.avg_pool2d"
    %0 = "ttir.avg_pool2d"(%arg0) <{kernel = array<i32: 2, 2>, stride = array<i32: 2, 2>, dilation = array<i32: 1, 1>, padding = array<i32: 0, 0, 2, 2>, ceil_mode = false, count_include_pad = true}> : (tensor<1x31x31x32xf32>) -> tensor<1x16x16x32xf32>
    return %0 : tensor<1x16x16x32xf32>
  }
}
