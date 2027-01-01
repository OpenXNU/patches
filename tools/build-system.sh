#!/bin/sh
set -eu

root=$(cd "$(dirname "$0")/.." && pwd)
cache=$root/$1
only=${2:-/}
jobs=${3:-1}
native=$(sed 's/^/--native-library /' "$root/native-libraries.txt")

build_library() {
	output=$root/build/system$1
	[ ! -e "$output" ] || return 0
	log=$root/build/logs$1.log
	mkdir -p "${output%/*}" "${log%/*}"
	if xpatch --cache "$cache" $native build --jobs 1 --cpu any --call-undeclared \
		--trap-unsupported "$1" "$root/macos-patches" "$output.partial" >"$log" 2>&1; then
		mv "$output.partial" "$output"
		echo "built  $1"
	else
		rm -f "$output.partial"
		echo "failed $1"
	fi
}

if [ "$only" = --one ]; then
	build_library "$3"
	exit
fi

list=$root/build/libraries.txt
mkdir -p "$root/build"
xpatch --cache "$cache" list | grep -vxF -f "$root/native-libraries.txt" | while read -r name; do
	case $name in "$only"*) echo "$name" ;; esac
done >"$list"
xargs -P "$jobs" -I{} "$0" "$1" --one {} <"$list"

built=0 total=0
while read -r name; do
	total=$((total + 1))
	[ ! -e "$root/build/system$name" ] || built=$((built + 1))
done <"$list"
echo "$built of $total libraries are in build/system, the logs of the others are in build/logs"
[ "$built" -gt 0 ]
