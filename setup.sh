#!/bin/bash

BASE_DIR="$(pwd)"

# Make a src and build directory
mkdir -p downloads      # Stores downloaded files
mkdir -p cross-src      # Stores the extracted downloads

# Clone binutils and gcc
echo "Downloading binutils and GCC"
cd $BASE_DIR/downloads
echo "Downloading binutils..."
curl https://mirrorservice.org/sites/sourceware.org/pub/binutils/releases/binutils-2.47.tar.xz -C - --progress-bar -o binutils.tar.xz
echo "Downloading GCC..."
curl https://mirrorservice.org/sites/sourceware.org/pub/gcc/releases/gcc-16.2.0/gcc-16.2.0.tar.xz -C - --progress-bar -o gcc.tar.xz

cd $BASE_DIR/cross-src

# echo "Extracting files..."
tar xf ../downloads/binutils.tar.xz --skip-old-files
tar xf ../downloads/gcc.tar.xz --skip-old-files

# Patch GCC
cd $BASE_DIR/cross-src
patch -p0 < ../gcc-16.2.patch

# Takes in 2 parameters:
#  - TARGET: either i686-elf or x86_64-elf
#  - PREFIX: install directory of the cross-compiler
build_target () {
    local TARGET=$1
    local PREFIX=$2
    local BUILD_PATH=$BASE_DIR/$TARGET-build
    export PATH="$PREFIX/bin:$PATH"

    mkdir -p $PREFIX        # Make the installation directory (eg: opt/cross)
    mkdir -p $BUILD_PATH    # Create the build folder for both binutils and gcc

    cd $BUILD_PATH
    mkdir -p build-binutils build-gcc

    # Build binutils
    echo "Building binutils for $TARGET"
    cd $BUILD_PATH/build-binutils

    $BASE_DIR/cross-src/binutils-2.47/configure --target=$TARGET --prefix="$PREFIX" --with-sysroot --disable-nls --disable-werror
    make
    make install

    # Build GCC
    echo "Building GCC for $TARGET"
    cd $BUILD_PATH/build-gcc
    $BASE_DIR/cross-src/gcc-16.2.0/configure --target=$TARGET --prefix="$PREFIX" --disable-nls --enable-languages=c,c++ --without-headers --enable-initfini-array --disable-hosted-libstdcxx
    make -j 8 all-gcc
    make -j 8 all-target-libgcc
    make -j 8 all-target-libstdc++-v3
    make install-gcc
    make install-target-libgcc
    make install-target-libstdc++-v3    
}

# Build the i686-elf cross-compiler
build_target i686-elf $BASE_DIR/opt/cross

# Build the x86_64-elf cross-compiler
build_target x86_64-elf $BASE_DIR/opt/cross64