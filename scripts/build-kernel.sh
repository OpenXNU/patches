#!/bin/sh
set -eu

url=https://github.com/PureDarwin/PureDarwin.git
base=8f47556a277a3edc26328405bfea2ac105378b8f

root=$(cd "$(dirname "$0")/.." && pwd)
source=$root/build/puredarwin

command -v nix >/dev/null 2>&1 || {
	echo "error: nix not found, see https://nixos.org/download" >&2
	exit 1
}

if [ ! -d "$source/.git" ]; then
	git init -q "$source"
fi
cd "$source"
if ! git cat-file -e "$base^{commit}" 2>/dev/null; then
	git fetch --depth 1 "$url" "$base"
fi
[ ! -d .git/rebase-apply ] || git am --abort
git checkout -q --force --detach "$base"
git clean -fdq

for patch in "$root"/kernel-patches/*.patch; do
	[ -e "$patch" ] || continue
	echo "Applying ${patch##*/}"
	git -c user.name=OpenXNU -c user.email=build@localhost am -q --whitespace=nowarn "$patch"
done

nix --extra-experimental-features 'nix-command flakes' build \
	"git+file://$source?shallow=1#kernel.xnu" --out-link "$root/build/kernel"
echo "Built $root/build/kernel/System/Library/Kernels/kernel"
