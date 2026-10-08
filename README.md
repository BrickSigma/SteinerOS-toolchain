# SteinerOS Toolchain
This repo contains a simple bash script for setting up a GCC cross-compiler targeting both the i686 and x86-64 architectures for SteinerOS, a hobby operating system that I am developing which can be found here: [SteinerOS](https://github.com/BrickSigma/SteinerOS).

The build script installs the following:
- GCC 16.2
- Binutils 2.47
- GNU-EFI

## How to run and install
To run, make sure you're in the same directory as `setup.sh`. From there, simply run `sh setup.sh` and wait for it to complete.

Once the script is done running, the `./opt` directory will be created containing two folders, `./opt/cross` and `./opt/cross64` which hold the i686 and x86_64 cross-compilers respectively. This will contain all the binaries, libraries, and includes for the toolchain. You can copy this folder out to a different location, and also add it to your PATH to use system-wide.