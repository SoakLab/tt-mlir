@echo off
rem Usage: windows\build_toolchain.cmd <toolchain folder> <jobs>
rem Builds flatbuffers and LLVM/MLIR from <toolchain folder>\src, where get_toolchain.py put them, and installs them there.
rem Keep the folder short: Windows refuses paths of more than 260 characters.
setlocal
if "%~2"=="" (echo Usage: windows\build_toolchain.cmd ^<toolchain folder^> ^<jobs^> & exit /b 1)
call "C:\Program Files (x86)\Microsoft Visual Studio\2022\BuildTools\VC\Auxiliary\Build\vcvars64.bat" >nul || exit /b 1
set "T=%~f1"
rem Keeps the name of this folder out of the messages inside the programs.
set "_CL_=/d1trimfile:%T%\"
if not exist "%T%\bin\flatc.exe" (
  cmake -G Ninja -S "%T%\src\flatbuffers" -B "%T%\b\f" -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX="%T%" -DFLATBUFFERS_BUILD_TESTS=OFF || exit /b 1
  cmake --build "%T%\b\f" -j %2 --target install || exit /b 1
)
rem The sources are UTF-8. DIA is Microsoft's reader for debug information; LLVM's use of it needs ATL, which Build Tools do not have.
set "CFLAGS=/utf-8"
set "CXXFLAGS=/utf-8"
cmake -G Ninja -S "%T%\src\llvm-project\llvm" -B "%T%\b\l" -DCMAKE_BUILD_TYPE=Release -DCMAKE_C_COMPILER=cl -DCMAKE_CXX_COMPILER=cl -DCMAKE_INSTALL_PREFIX="%T%" ^
 -DLLVM_ENABLE_PROJECTS=mlir -DLLVM_TARGETS_TO_BUILD=host -DLLVM_ENABLE_ASSERTIONS=ON -DLLVM_ENABLE_DIA_SDK=OFF -DLLVM_CCACHE_BUILD=OFF ^
 -DLLVM_BUILD_TOOLS=OFF -DLLVM_INSTALL_UTILS=ON -DLLVM_INSTALL_GTEST=ON -DLLVM_INCLUDE_TESTS=ON -DLLVM_INCLUDE_EXAMPLES=OFF -DLLVM_INCLUDE_BENCHMARKS=OFF ^
 -DLLVM_INCLUDE_DOCS=OFF -DLLVM_ENABLE_OCAMLDOC=OFF -DMLIR_INCLUDE_TESTS=OFF -DMLIR_INCLUDE_INTEGRATION_TESTS=OFF -DMLIR_ENABLE_BINDINGS_PYTHON=OFF || exit /b 1
if "%3"=="configure" exit /b 0
cmake --build "%T%\b\l" -j %2 --target install || exit /b 1
