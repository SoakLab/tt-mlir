# tt-mlir on Windows

tt-mlir is the compiler inside TT-Forge. This branch builds its two programs `ttmlir-opt.exe` and `ttmlir-translate.exe` on
**Windows 11** with Microsoft's compiler. They turn a model, written as StableHLO or TTIR, into Python code that calls TT-NN.
[ttnn for Windows](https://github.com/SoakLab/tt-metal/tree/p150-windows/windows) runs that code on a card with the
[tt-wind](https://github.com/SoakLab/tt-wind) driver.
A community project, not made or supported by Tenstorrent. [한국어](README.ko.md)

**To run models, take [TT-Forge for Windows](https://github.com/SoakLab/tt-forge/tree/windows/windows)**: its wheel holds both programs
and everything around them. This page is for those who build or change the compiler.

## Versions

[Which parts you need](https://github.com/SoakLab/tt-wind/blob/p100-p150/docs/which.md) shows how all the Windows ports fit together.

| Part | Version |
|---|---|
| tt-mlir | 0.0.4231, the 4231st commit after upstream's tag `v0.0` |
| LLVM, StableHLO, Shardy, FlatBuffers | the commits that [env/CMakeLists.txt](../env/CMakeLists.txt) names, with upstream's patches |
| ttnn that the generated code calls | 0.81.0.dev20261017+windows2. Upstream builds this tt-mlir against an older tt-metal of September 2026 |

## Build

Needs Visual Studio 2022 Build Tools with the C++ workload (its CMake and Ninja are used), Python 3.13, Git, about 30 GB of disk
and 32 GB of memory. LLVM takes an hour or more.

```bat
git clone -b windows https://github.com/SoakLab/tt-mlir.git C:\tm\src
cd C:\tm\src
py -3.13 windows\get_toolchain.py C:\tm\t
windows\build_toolchain.cmd C:\tm\t 6
py -3.13 -m venv C:\tm\venv
C:\tm\venv\Scripts\python -m pip install lit filecheck
windows\build.cmd C:\tm\t C:\tm\b C:\tm\venv 6
```

- Keep the folder names short: Windows refuses paths of more than 260 characters.
- The number is how many files are compiled at once. Take 2 GB of free memory for each.
- The programs are then in `C:\tm\b\bin`.

## Use

```bat
ttmlir-opt --stablehlo-to-ttir-pipeline "--ttir-to-emitpy-pipeline=mock-system-desc-arch=blackhole" model.mlir -o lowered.mlir
ttmlir-translate --mlir-to-python lowered.mlir -o model.py
```

`mock-system-desc-arch=blackhole` makes the compiler plan for a Blackhole card with 11 x 10 cores, 110 in all. That is what ttnn uses
of a p150a with firmware 19.5 or later.

## What has been tested

On one PC with Windows 11 and Visual Studio 2022 Build Tools (compiler 19.44):

- The compiler tests in `test/ttmlir`, those of upstream and those added here: of 2195 files, 1880 pass and 313 are skipped because they need the op model or another
  card. Two do not pass:
  - `Translate/LLVM/dylib.mlir` needs the linker lld, which this build leaves out. It makes an ELF library for the runtime on Linux.
  - `Dialect/TTKernel/no_colon_mnemonics.mlir` stops at the quotation marks in its command line. The check inside it, run by itself, passes.
- Upstream's unit tests in `test/unittests`: all 137 pass.
- PyTorch, JAX and ONNX models, from the model to a result on the card: see [TT-Forge for Windows](https://github.com/SoakLab/tt-forge/tree/windows/windows#what-has-been-tested).

To run the tests, first build them with `windows\build.cmd C:\tm\t C:\tm\b C:\tm\venv 6 MLIRUnitTests`. The four variables only have to
be set, their folders are not used here:

```bat
set PYTHONUTF8=1
set TT_MLIR_HOME=C:\tm\src
set TT_METAL_HOME=C:\tm\src
set TT_METAL_RUNTIME_ROOT=C:\tm\src
set TT_METAL_BUILD_HOME=C:\tm\src
set PATH=C:\tm\t\bin;%PATH%
C:\tm\venv\Scripts\python C:\tm\t\src\llvm-project\llvm\utils\lit\lit.py -q C:\tm\b\test\ttmlir C:\tm\b\test\unittests
```

## What is not ported

- The runtime (`ttrt`, flatbuffer files) and the op model, which needs that runtime. The options for them stop with a message.
- The Python bindings, tt-explorer and tt-alchemist.
- `ttnn.tt_lang_op`: kernels in TT-Lang inside a model. TT-Lang by itself [works](https://github.com/SoakLab/tt-lang/tree/windows/windows).

## What was changed

| Part | Change |
|---|---|
| CMake files | options for Microsoft's compiler; `TTMLIR_ENABLE_LLD`, `TTMLIR_ENABLE_TT_LANG_PYBIND_RESOLVER` and `TTMLIR_ENABLE_DOCS`, which are on as before unless you turn them off; texts longer than 16 KB in several pieces |
| C++ | what only Clang and GCC know, in LLVM's portable names; `registerDevice` declared with the result type it is defined with, because the names that Microsoft's compiler gives to functions contain it |
| Unit tests | the names of folders and the setting of a variable |

`git log` shows every change.

## Corrected results

Some models were converted without an error and then gave wrong numbers, or were refused although the card can run them. This branch
corrects what the tests of [TT-Forge for Windows](https://github.com/SoakLab/tt-forge/tree/windows/windows) found:

| Operation | Before | Now |
|---|---|---|
| Gather with several indexed dimensions, one of them of size 1 | rows of the wrong place | the right rows |
| Rows picked by index, `sort` and `topk` | in 16 bits: numbers that are close together became equal | 32 bits stay 32 bits. Picking rows needs ttnn 0.81.0.dev20261017+windows2 |
| Float to integer and back | left out, so the fraction stayed | done |
| Conversion to bool | small numbers became false | false for 0 only |
| Signed integers of 8 and 16 bits | negative numbers became large positive ones | kept in 32 bits |
| `stablehlo.remainder` | the sign of the divisor | the sign of the dividend |
| Transposed convolutions of one dimension, of JAX, and with `SAME` padding | mirrored kernel, or refused | right |
| Max pooling with padding on one side of more than half the window | the added border counted as 0 | the border never wins |
| A sum over windows, divided by the size of the window | stopped the compiler when the divisor was not an integer. When the sum was used elsewhere too, it became the average there | right |
| `argmin` of JAX, `dynamic_update_slice` at a fixed place | refused | converted |
| Average pooling with padding, computed on the PC for constants | wrong shape, sides of the padding mixed up | right |
| Tables of constants that pass through an embedding; some reshapes with trailing dimensions of size 1 | stopped the compiler | converted |

`test/ttmlir` has a test for each of the changes in C++.

## Questions and problems

Please [open an issue](https://github.com/SoakLab/tt-mlir/issues) in this repository, in English or Korean. Tenstorrent does not support this port. It helps to give
the command, the whole error text and the versions of Windows, of the driver and of the packages.

## Licences

tt-mlir and the changes are under the Apache License 2.0. The programs hold code of StableHLO, Shardy and FlatBuffers
(Apache License 2.0) and LLVM (Apache License 2.0 with LLVM exceptions).
