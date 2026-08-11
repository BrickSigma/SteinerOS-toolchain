#!/bin/bash

# Setup variables
BASE_DIR="$(pwd)"

PREFIX="$BASE_DIR/opt/cross"
TARGET=x86_64-elf
export PATH="$PREFIX/bin:$PATH"

# Make a src and build directory
mkdir -p downloads     # Stores downloaded files
mkdir -p cross-src     # Stores the extracted downloads
mkdir -p cross-build   # Holds the built binaries
mkdir -p opt/cross  # Location of final binaries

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

cd $BASE_DIR/cross-build
mkdir -p build-binutils build-gcc

# Build binutils
echo "Building binutils"
cd $BASE_DIR/cross-build/build-binutils

$BASE_DIR/cross-src/binutils-2.47/configure --target=$TARGET --prefix="$PREFIX" --with-sysroot --disable-nls --disable-werror
make
make install

# Build GCC
# First load the patch file
cd $BASE_DIR/cross-src
patch -p0 < ../gcc-16.2.patch

# Now configure and build GCC
cd $BASE_DIR/cross-build/build-gcc
$BASE_DIR/cross-src/gcc-16.2.0/configure --target=$TARGET --prefix="$PREFIX" --disable-nls --enable-languages=c,c++ --without-headers --enable-initfini-array --disable-hosted-libstdcxx
make -j 8 all-gcc
make -j 8 all-target-libgcc
make -j 8 all-target-libstdc++-v3
make install-gcc
make install-target-libgcc
make install-target-libstdc++-v3
