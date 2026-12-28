# 윈도우용 tt-mlir

tt-mlir은 TT-Forge 안에 있는 컴파일러입니다. 이 가지(branch)는 그 두 프로그램 `ttmlir-opt.exe`와 `ttmlir-translate.exe`를 **윈도우 11**에서
마이크로소프트 컴파일러로 만듭니다. 두 프로그램은 StableHLO나 TTIR(모델을 적는 글 형식)로 된 모델을 TT-NN을 부르는 파이썬 코드로 바꿉니다.
그 코드는 [윈도우용 ttnn](https://github.com/SoakLab/tt-metal/tree/p150-windows/windows)이 [tt-wind](https://github.com/SoakLab/tt-wind)
드라이버로 카드에서 돌립니다.
개인이 만든 것이고 Tenstorrent가 만들거나 지원하지 않습니다. [English](README.md)

**모델을 돌리려면 [윈도우용 TT-Forge](https://github.com/SoakLab/tt-forge/blob/windows/windows/README.ko.md)를 쓰세요.** 두 프로그램과 필요한
것이 모두 들어 있습니다. 이 글은 컴파일러를 직접 만들거나 고치려는 분을 위한 것입니다.

## 버전

윈도우용 포트들이 서로 어떻게 이어지는지는 [무엇이 필요한가요](https://github.com/SoakLab/tt-wind/blob/p100-p150/docs/which.ko.md)에 있습니다.

| 부분 | 버전 |
|---|---|
| tt-mlir | 0.0.4231 (원본의 `v0.0` 표시 뒤 4231번째 커밋) |
| LLVM, StableHLO, Shardy, FlatBuffers | [env/CMakeLists.txt](../env/CMakeLists.txt)에 적힌 커밋과 원본의 패치 |
| 만들어진 코드가 부르는 ttnn | 0.81.0.dev20261017+windows2. 원본은 이 tt-mlir을 2026년 9월의 더 옛 tt-metal로 빌드합니다 |

## 직접 빌드하기

필요한 것: Visual Studio 2022 Build Tools의 C++ 도구(그 안의 CMake와 Ninja를 씁니다), 파이썬 3.13, Git, 디스크 약 30GB, 메모리 32GB.
LLVM에 한 시간 넘게 걸립니다.

```bat
git clone -b windows https://github.com/SoakLab/tt-mlir.git C:\tm\src
cd C:\tm\src
py -3.13 windows\get_toolchain.py C:\tm\t
windows\build_toolchain.cmd C:\tm\t 6
py -3.13 -m venv C:\tm\venv
C:\tm\venv\Scripts\python -m pip install lit filecheck
windows\build.cmd C:\tm\t C:\tm\b C:\tm\venv 6
```

- 폴더 이름은 짧게 하세요. 윈도우는 260자가 넘는 경로를 거절합니다.
- 숫자는 한꺼번에 컴파일할 파일 수입니다. 하나에 빈 메모리 2GB씩 잡으세요.
- 만들어진 프로그램은 `C:\tm\b\bin`에 있습니다.

## 쓰는 법

```bat
ttmlir-opt --stablehlo-to-ttir-pipeline "--ttir-to-emitpy-pipeline=mock-system-desc-arch=blackhole" model.mlir -o lowered.mlir
ttmlir-translate --mlir-to-python lowered.mlir -o model.py
```

`mock-system-desc-arch=blackhole`은 코어가 11×10, 모두 110개인 Blackhole 카드에 맞춰 계획하라는 뜻입니다. 펌웨어 19.5 이후의 p150a에서
ttnn이 쓰는 코어 수와 같습니다.

## 확인한 것

PC 한 대(윈도우 11, Visual Studio 2022 Build Tools의 컴파일러 19.44)에서 확인했습니다.

- 원본의 시험에 이 가지에서 더한 것을 합친 컴파일러 시험(`test/ttmlir`): 파일 2195개 중 1880개가 통과했습니다. 313개는 op model이나 다른 카드가 있어야 해서 건너뜁니다.
  통과하지 못한 것은 두 개입니다.
  - `Translate/LLVM/dylib.mlir`: 이 빌드에서 뺀 링커 lld가 있어야 합니다. 리눅스용 실행기가 쓰는 ELF 라이브러리를 만드는 시험입니다.
  - `Dialect/TTKernel/no_colon_mnemonics.mlir`: 명령 줄의 따옴표에서 멈춥니다. 그 안의 검사만 따로 돌리면 통과합니다.
- 원본의 단위 시험(`test/unittests`): 137개가 모두 통과했습니다.
- PyTorch, JAX, ONNX 모델을 카드의 결과까지: [윈도우용 TT-Forge](https://github.com/SoakLab/tt-forge/blob/windows/windows/README.ko.md)에 적었습니다.

시험을 돌리려면 먼저 `windows\build.cmd C:\tm\t C:\tm\b C:\tm\venv 6 MLIRUnitTests`로 시험을 빌드합니다. 아래 변수 네 개는 값이 있기만 하면
됩니다. 여기서는 그 폴더를 쓰지 않습니다.

```bat
set PYTHONUTF8=1
set TT_MLIR_HOME=C:\tm\src
set TT_METAL_HOME=C:\tm\src
set TT_METAL_RUNTIME_ROOT=C:\tm\src
set TT_METAL_BUILD_HOME=C:\tm\src
set PATH=C:\tm\t\bin;%PATH%
C:\tm\venv\Scripts\python C:\tm\t\src\llvm-project\llvm\utils\lit\lit.py -q C:\tm\b\test\ttmlir C:\tm\b\test\unittests
```

## 옮기지 않은 것

- 실행기(`ttrt`, flatbuffer 파일)와, 그것이 있어야 하는 op model. 이것을 켜면 안내를 내고 멈춥니다.
- 파이썬 연결, tt-explorer, tt-alchemist.
- `ttnn.tt_lang_op`(모델 안에 TT-Lang 커널을 넣는 기능). TT-Lang 자체는 [됩니다](https://github.com/SoakLab/tt-lang/blob/windows/windows/README.ko.md).

## 바꾼 것

| 부분 | 바꾼 내용 |
|---|---|
| CMake 파일 | 마이크로소프트 컴파일러의 설정. `TTMLIR_ENABLE_LLD`, `TTMLIR_ENABLE_TT_LANG_PYBIND_RESOLVER`, `TTMLIR_ENABLE_DOCS` 선택지(끄지 않으면 전과 같음). 16KB가 넘는 글은 여러 조각으로 |
| C++ | Clang과 GCC만 아는 표현을 LLVM의 공용 이름으로. `registerDevice`의 선언과 정의가 돌려주는 형식이 서로 달라 맞춤(마이크로소프트 컴파일러는 함수 이름에 이 형식을 넣기 때문에 연결이 안 됨) |
| 단위 시험 | 폴더 이름을 적는 방식과 환경 변수를 넣는 방법 |

모든 변경은 `git log`에 있습니다.

## 바로잡은 계산

오류 없이 변환되고도 틀린 수가 나오거나, 카드가 할 수 있는데도 거절되는 모델이 있었습니다. [윈도우용 TT-Forge](https://github.com/SoakLab/tt-forge/blob/windows/windows/README.ko.md)를 시험하며 찾은 것을 이 가지에서 고쳤습니다.

| 연산 | 전 | 지금 |
|---|---|---|
| 크기가 1인 차원이 섞인 여러 차원에서 번호로 값 모으기 | 다른 자리의 줄이 나옴 | 맞는 줄 |
| 번호로 줄 고르기, `sort`, `topk` | 16비트로 계산해서 서로 가까운 수가 같아짐 | 32비트를 유지. 줄 고르기에는 ttnn 0.81.0.dev20261017+windows2가 필요 |
| 실수를 정수로 바꿨다가 다시 실수로 | 없던 일로 해서 소수점 아래가 남음 | 바꿈 |
| 참·거짓으로 바꾸기 | 작은 수가 거짓이 됨 | 0만 거짓 |
| 부호 있는 8·16비트 정수 | 음수가 큰 양수가 됨 | 32비트에 담아 유지 |
| `stablehlo.remainder`(나머지) | 나누는 수의 부호를 따름 | 나눠지는 수의 부호를 따름 |
| 1차원, JAX, `SAME` 여백의 거꾸로 합성곱(transposed convolution) | 필터가 뒤집히거나 거절됨 | 맞음 |
| 한쪽 여백이 창의 절반보다 큰 최댓값 고르기(max pooling) | 덧붙인 테두리를 0으로 셈 | 테두리는 뽑히지 않음 |
| 창마다 더한 뒤 창의 크기로 나누기 | 나누는 수가 정수 형식이 아니면 컴파일러가 멈춤. 더한 값을 다른 곳에도 쓰면 그곳에서 평균으로 바뀜 | 맞음 |
| JAX의 `argmin`, 정해진 자리의 `dynamic_update_slice`(일부 바꾸기) | 거절됨 | 변환됨 |
| 여백이 있는 평균 고르기를 상수에 대해 PC에서 미리 계산할 때 | 모양이 틀리고 여백의 방향이 섞임 | 맞음 |
| 번호로 고르는 상수 표, 크기 1인 차원으로 끝나는 일부 모양 바꾸기 | 컴파일러가 멈춤 | 변환됨 |

C++에서 바꾼 것마다 `test/ttmlir`에 시험이 있습니다.

## 묻거나 알리기

이 저장소의 [이슈](https://github.com/SoakLab/tt-mlir/issues)에 한국어나 영어로 남겨 주세요. Tenstorrent는 이 윈도우판을 지원하지 않습니다. 실행한 명령, 오류 글 전체,
윈도우와 드라이버와 꾸러미의 버전을 함께 적어 주시면 도움이 됩니다.

## 라이선스

tt-mlir과 바꾼 부분은 Apache License 2.0입니다. 프로그램에는 StableHLO, Shardy, FlatBuffers(Apache License 2.0)와 LLVM(LLVM 예외가 붙은
Apache License 2.0)의 코드가 들어 있습니다.
