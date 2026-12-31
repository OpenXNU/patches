#!/bin/sh
set -eu

root=$(cd "$(dirname "$0")/.." && pwd)
source=$root/build/puredarwin
base=$(sed -n 's/^base=//p' "$root/tools/kernel-source.sh")

if [ -n "$(git -C "$source" status --porcelain)" ]; then
	echo "error: commit your changes in $source first" >&2
	exit 1
fi

new=$(mktemp -d)
trap 'rm -rf "$new"' EXIT
git -C "$source" format-patch -q --zero-commit --no-signature --no-numbered --abbrev=12 \
	-o "$new" "$base..HEAD"
if [ -z "$(ls "$new")" ]; then
	echo "error: $source has no commits after PureDarwin, run make kernel-source first" >&2
	exit 1
fi
rm -f "$root"/kernel-patches/*.patch
mv "$new"/*.patch "$root/kernel-patches/"
git -C "$source" update-ref refs/openxnu/applied HEAD
git -C "$root" status --short kernel-patches
