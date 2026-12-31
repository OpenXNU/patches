<picture>
  <source media="(prefers-color-scheme: dark)" srcset=".github/logo-dark.svg">
  <img src=".github/logo-light.svg" alt="OpenXNU" width="320">
</picture>

# OpenXNU Patches

A collection of patches designed to make macOS run on Xpatch and PureDarwin.

* `kernel-patches` is applied to [PureDarwin](https://github.com/PureDarwin/PureDarwin)
* `macos-patches` is applied to macOS libraries with [xpatch](https://github.com/OpenXNU/xpatch)

## Building

### Kernel

You will need [Nix](https://nixos.org/download) and Git.

```shell
make
```

This downloads PureDarwin, applies the patches and builds the kernel. The result is placed in `build/kernel`.

### Libraries

You will need Rust 1.88 or later and LLVM 21 (`clang` and `ld64.lld`). Install xpatch first:

```shell
make xpatch
```

Then build a library from your own copy of macOS:

```shell
make library INPUT=path/to/library.dylib
```

The result is placed in `build/libraries`.

## License

This project is licensed under the [MIT License](LICENSE).

The kernel patches are under the license of the files they change. Some of them contain parts of XNU, IOHIDFamily and IOGraphics, which Apple released under the [Apple Public Source License 2.0](LICENSES/APSL-2.0.txt). PureDarwin's own files are under [MPL-2.0](LICENSES/MPL-2.0.txt) or [BSD-2-Clause](LICENSES/BSD-2-Clause.txt).

No proprietary Apple code is included in this repository.

This project is not affiliated with Apple Inc. macOS is a trademark of Apple Inc.
