@echo off
rem Usage: windows\build.cmd <toolchain folder> <build folder> <Python environment> <jobs> [targets]
rem Builds ttmlir-opt and ttmlir-translate. The toolchain is what build_toolchain.cmd made.
setlocal
if "%~4"=="" (echo Usage: windows\build.cmd ^<toolchain folder^> ^<build folder^> ^<Python environment^> ^<jobs^> [targets] & exit /b 1)
call "C:\Program Files (x86)\Microsoft Visual Studio\2022\BuildTools\VC\Auxiliary\Build\vcvars64.bat" >nul || exit /b 1
set "TTMLIR_TOOLCHAIN_DIR=%~f1"
set "TTMLIR_VENV_DIR=%~f3"
set TTMLIR_ENV_ACTIVATED=1
set PYTHONUTF8=1
rem Keeps the names of these folders out of the messages inside the programs.
for %%i in ("%~dp0..") do set "_CL_=/d1trimfile:%%~fi\ /d1trimfile:%~f2\ /d1trimfile:%~f1\"
set "PATH=%~f1\bin;%PATH%"
rem 0.0.4231 is the last commit of upstream that this branch comes from: tag v0.0 and the commits since then.
if not exist "%~f2\build.ninja" (
  cmake -G Ninja -S "%~dp0.." -B "%~f2" -DCMAKE_BUILD_TYPE=Release -DCMAKE_C_COMPILER=cl -DCMAKE_CXX_COMPILER=cl -DCMAKE_PREFIX_PATH="%~f1" ^
   -DTTMLIR_VERSION=0.0.4231 -DTTMLIR_ENABLE_STABLEHLO=ON -DTTMLIR_ENABLE_LLD=OFF -DTTMLIR_ENABLE_TT_LANG_PYBIND_RESOLVER=OFF -DTTMLIR_ENABLE_SHARED_LIB=OFF ^
   -DTTMLIR_ENABLE_BINDINGS_PYTHON=OFF -DTTMLIR_ENABLE_ALCHEMIST=OFF -DTTMLIR_ENABLE_EXPLORER=OFF -DTTMLIR_ENABLE_TTRT=OFF -DTTMLIR_ENABLE_DOCS=OFF || exit /b 1
)
set "BUILD=%~f2"
set JOBS=%4
shift & shift & shift & shift
if "%1"=="" (cmake --build "%BUILD%" -j %JOBS% --target ttmlir-opt ttmlir-translate) else (cmake --build "%BUILD%" -j %JOBS% --target %1 %2 %3 %4 %5)
