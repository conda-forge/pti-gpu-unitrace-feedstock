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
  set "INCLUDE=%BUILD_PREFIX%\include;%INCLUDE%"
  set "_SRC_DIR=.\tools\unitrace"
  set "BLD_DIR=.\tools\unitrace\build"
  REM Disable OpenMP for Unitrace build on Window (missing omp-tools.h)
  set "CMAKE_ARGS=-DBUILD_WITH_OMP=0 -DUNITRACE_COMMIT_HASH=%UNITRACE_COMMIT_HASH%"
) else (
  if not defined PTI_COMMIT_HASH (
    echo PTI_COMMIT_HASH must be set in meta.yaml
    exit /b 1
  )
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
