#!/bin/sh
set -eu

repo=https://github.com/OpenXNU/xpatch.git
rev=c626341980e8989983894e41d1979d98f4886e61

missing=
for tool in cargo git clang ld64.lld; do
	command -v "$tool" >/dev/null 2>&1 || missing="$missing $tool"
done
if [ -n "$missing" ]; then
	echo "error: not found:$missing" >&2
	echo "xpatch needs Rust 1.88 or later and LLVM 21." >&2
	exit 1
fi

cargo install --locked --git "$repo" --rev "$rev" xpatch
