#!/bin/bash
target=$1

BASE_DIR="$(pwd)"

# Make a src and build directory
mkdir -p downloads      # Stores downloaded files
mkdir -p cross-src      # Stores the extracted downloads

# Used to download GCC and binutils and also patch GCC
download_cross_compiler_source() {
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
}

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

setup_gnu_efi() {
    mkdir -p "$BASE_DIR/opt/cross"
    cd "$BASE_DIR/opt/cross"
    git clone https://github.com/ncroxon/gnu-efi.git
    cd gnu-efi
    make ARCH=ia32
    make ARCH=x86_64
}

show_help() {
    echo "SteinerOS Cross-Compiler Toolchain Script"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo "This BASH script is used to help select which cross-compilers or developer libraries
you would like to compile and use to build SteinerOS (as well as the Amadeus Bootloader)."
    echo ""
    echo "USAGE: sh setup.sh [all|i686|x86_64|gnu-efi] [--help]"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    printf "%-15s Build all tragets (i686, x86_64 cross-compiler, and GNU-EFI)\n" "all"
    printf "%-15s Build the i686 cross-compiler\n" "i686"
    printf "%-15s Build the x86_64 cross-compiler\n" "x86_64"
    printf "%-15s Build GNU-EFI\n" "gnu-efi"
    echo ""
    printf "%-15s Show this help message\n" "--help"
    echo ""
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo "Copyright (C) 2026 Mohamed Junaid Chaudhry"
    echo "Licensed under the MIT License.
See the LICENSE file or <https://opensource.org> for details."
}

cd $BASE_DIR

case $target in
    all)
        download_cross_compiler_source
        build_target i686-elf $BASE_DIR/opt/cross
        build_target x86_64-elf $BASE_DIR/opt/cross64
        setup_gnu_efi
        ;;

    i686)
        download_cross_compiler_source
        build_target i686-elf $BASE_DIR/opt/cross
        ;;
    
    x86_64)
        download_cross_compiler_source
        build_target x86_64-elf $BASE_DIR/opt/cross64
        ;;

    gnu-efi)
        setup_gnu_efi
        ;;

    *)
        show_help
        ;;
esac