# OpenXNU Patches

A collection of patches designed to make macOS run on Xpatch and PureDarwin.

* `kernel-patches` is applied to [PureDarwin](https://github.com/PureDarwin/PureDarwin)
* `xpatch-patches` is applied to macOS libraries with [xpatch](https://github.com/OpenXNU/xpatch)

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

This project is licensed under the [MIT License](LICENSE). No Apple source code is included in this repository.
