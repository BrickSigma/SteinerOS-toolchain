# SteinerOS Toolchain
This repo contains a simple bash script for setting up a GCC cross-compiler targeting the x86-64 architecture for SteinerOS, a hobby operating system that I am developing which can be found here: [SteinerOS](https://github.com/BrickSigma/SteinerOS).

The build script installs the following:
- GCC 15.2
- Binutils 2.45
- GNU-EFI

## How to run and install
To run, make sure you're in the same directory as `setup.sh`. From there, simply run `sh setup.sh` and wait for it to complete.

Once the script is done running, a new directory will be created called `./opt/cross` inside the same folder. This will contain all the binaries, libraries, and includes for the toolchain. You can copy this folder out to a different location, and also add it to your PATH to use system-wide.