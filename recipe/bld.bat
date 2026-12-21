SETLOCAL EnableDelayedExpansion
@echo on

pushd "%SRC_DIR%" || exit /b !ERRORLEVEL!

set "_SRC_DIR="
set "BLD_DIR="
set "CMAKE_ARGS="

if "%PKG_NAME%" == "pti-gpu-unitrace" (
  if not defined UNITRACE_COMMIT_HASH (
    echo UNITRACE_COMMIT_HASH must be set in meta.yaml
    exit /b 1
  )
  set "LIB=%BUILD_PREFIX%\Library\lib;%BUILD_PREFIX%\compiler\lib;%LIB%"
  REM On Windows, OMP comes from Intel compiler. Include that directory
  REM in the build for Unitrace to support OMP on Windows.
  set "INCLUDE=%BUILD_PREFIX%\include;%PREFIX%\opt\compiler\include;%INCLUDE%"
  set "_SRC_DIR=.\tools\unitrace"
  set "BLD_DIR=.\tools\unitrace\build"
  set "CMAKE_ARGS=-DBUILD_WITH_MPI=OFF -DUNITRACE_COMMIT_HASH=%UNITRACE_COMMIT_HASH%"
) else (
  if not defined PTI_COMMIT_HASH (
    echo PTI_COMMIT_HASH must be set in meta.yaml
    exit /b 1
  )
  set "CXXFLAGS=%CXXFLAGS% /Zc:lambda"
  set "_SRC_DIR=.\sdk"
  set "BLD_DIR=.\sdk\build"
  set "CMAKE_ARGS=-DBUILD_TESTING=OFF -DPTI_COMMIT_HASH=%PTI_COMMIT_HASH%"
)

cmake %CMAKE_ARGS% ^
    -G Ninja ^
    -DCMAKE_BUILD_TYPE=Release ^
    -DCMAKE_VERBOSE_MAKEFILE=ON ^
    -DCMAKE_INSTALL_PREFIX:STRING=%LIBRARY_PREFIX% ^
    -S %_SRC_DIR% ^
    -B %BLD_DIR% || exit /b !ERRORLEVEL!

cmake --build %BLD_DIR% || exit /b !ERRORLEVEL!

if "%PKG_NAME%" == "pti-gpu-unitrace" (
    cmake --install %BLD_DIR% --prefix=%LIBRARY_PREFIX% || exit /b !ERRORLEVEL!
)

popd
