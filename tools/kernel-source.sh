#!/bin/sh
set -eu

url=https://github.com/PureDarwin/PureDarwin.git
base=8f47556a277a3edc26328405bfea2ac105378b8f

root=$(cd "$(dirname "$0")/.." && pwd)
source=$root/build/puredarwin
applied=refs/openxnu/applied

if [ ! -d "$source/.git" ]; then
	git init -q "$source"
fi
cd "$source"
if git rev-parse -q --verify "$applied" >/dev/null; then
	if [ "$(git rev-parse HEAD)" != "$(git rev-parse "$applied")" ] ||
		[ -n "$(git status --porcelain)" ]; then
		echo "$source has your own changes, the patches are not applied again"
		exit
	fi
fi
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
git update-ref "$applied" HEAD
