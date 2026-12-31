#!/bin/sh
set -eu

root=$(cd "$(dirname "$0")/.." && pwd)
source=$root/build/puredarwin

command -v nix >/dev/null 2>&1 || {
	echo "error: nix not found, see https://nixos.org/download" >&2
	exit 1
}

"$root/tools/kernel-source.sh"

nix --extra-experimental-features 'nix-command flakes' build \
	"git+file://$source?shallow=1#kernel.xnu" --out-link "$root/build/kernel"
echo "Built $root/build/kernel/System/Library/Kernels/kernel"
