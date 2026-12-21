#!/bin/bash

set -euxo pipefail

if [ "$PKG_NAME" == "pti-gpu-unitrace" ]; then
    SRC_DIR=./tools/unitrace
    BLD_DIR=./tools/unitrace/build
    CMAKE_ARGS=(
        "-DUNITRACE_COMMIT_HASH=${UNITRACE_COMMIT_HASH:?must be set in meta.yaml}"
        "-DUNITRACE_INSTALL_MAN_PAGE=ON"
    )
else
    SRC_DIR=./sdk
    BLD_DIR=./sdk/build
    CMAKE_ARGS=(
        "-DBUILD_TESTING=OFF"
        "-DPTI_COMMIT_HASH=${PTI_COMMIT_HASH:?must be set in meta.yaml}"
    )
fi

cmake "${CMAKE_ARGS[@]}" \
    -G Ninja \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_VERBOSE_MAKEFILE=ON \
    -DCMAKE_INSTALL_PREFIX:STRING=${PREFIX} \
    -S ${SRC_DIR} \
    -B ${BLD_DIR}
cmake --build ${BLD_DIR}

if [ "$PKG_NAME" == "pti-gpu-unitrace" ]; then
    cmake --install ${BLD_DIR} --prefix=${PREFIX}
fi
