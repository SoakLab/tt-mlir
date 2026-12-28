// RUN: ttmlir-opt --ttir-to-ttnn-backend-pipeline="enable-const-eval=true enable-cpu-hoisted-const-eval=false" -o %t %s
// RUN: FileCheck %s --input-file=%t
// RUN: ttmlir-opt --ttir-to-ttnn-backend-pipeline="enable-const-eval=true enable-cpu-hoisted-const-eval=true" -o %t %s
// RUN: FileCheck %s --input-file=%t --check-prefix=HOISTED

// Both operands are known in advance, so the embedding moves into a const-eval
// function. Its arguments keep the layout that the caller has them in.

// CHECK-LABEL: func.func private @embedding_const_eval_const_eval_0
// CHECK: = "ttnn.embedding"
// CHECK-LABEL: func.func @embedding_const_eval(
// CHECK: ttcore.load_cached(@embedding_const_eval_const_eval_0
// HOISTED: ttcore.load_cached(@embedding_const_eval_const_eval_0
func.func @embedding_const_eval(%indices: tensor<1x128xui32> {ttcore.argument_type = #ttcore.argument_type<constant>},
                                %table: tensor<512x64xbf16> {ttcore.argument_type = #ttcore.argument_type<parameter>},
                                %x: tensor<1x128x64xbf16> {ttcore.argument_type = #ttcore.argument_type<input>}) -> tensor<1x128x64xbf16> {
    %0 = "ttir.embedding"(%indices, %table) : (tensor<1x128xui32>, tensor<512x64xbf16>) -> tensor<1x128x64xbf16>
    %1 = "ttir.add"(%x, %0) : (tensor<1x128x64xbf16>, tensor<1x128x64xbf16>) -> tensor<1x128x64xbf16>
    return %1 : tensor<1x128x64xbf16>
}
