# chdman

Can be built on [Termux](https://github.com/termux/termux-app/releases/latest).

This repository is a fork of [MAME](https://github.com/mamedev/mame/).

For real contributors to the chdman utility, please visit their repository.

## Compilation

### Install dependencies

#### Termux
```bash
pkg update && pkg upgrade -y
pkg install build-essential git cmake ninja zlib zstd libflac utf8proc
```

> [!Note]
> Installing `zlib`, `zstd`, `libflac`, and `utf8proc` allows CMake to link against Termux's native system libraries instead of building the vendored copies (and avoids Android NDK/CMake version issues in vendored `zlib`/`zstd`).

#### Debian / Ubuntu
```bash
sudo apt update
sudo apt install build-essential git cmake ninja-build zlib1g-dev libzstd-dev libflac-dev libutf8proc-dev
```

> [!Note]
> On Debian/Ubuntu, the Ninja package is called `ninja-build` instead of `ninja`. If system library packages are omitted on standard desktop platforms, CMake will automatically fall back to building the vendored dependencies.

### Build chdman

```bash
git clone https://github.com/ddCeka/chdman.git --depth 1
cd chdman
cmake -B build -G Ninja
cmake --build build
```

The `chdman` binary will be in the `build/` directory.

### Install on Termux

After compiling, install it to your Termux `bin` directory using CMake:
```bash
cmake --install build --prefix $PREFIX
```

Or copy the binary manually:
```bash
cp build/chdman $PREFIX/bin/
```
