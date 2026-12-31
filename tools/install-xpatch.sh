#!/bin/sh
set -eu

repo=https://github.com/OpenXNU/xpatch.git
rev=b036e300a5df24499fb890e7f7d53c7836adef25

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
