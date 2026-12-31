#!/bin/sh
set -eu

version=${1:-27.3.1}
catalog=https://swscan.apple.com/content/catalogs/others/index-27-26-15-14-13-12-10.16-10.15-10.14-10.13-10.12-10.11-10.10-10.9-mountainlion-lion-snowleopard-leopard.merged-1.sucatalog

root=$(cd "$(dirname "$0")/.." && pwd)
output=$root/build/macos-$version

url=
list=$(curl -fsS --compressed "$catalog")
for package in $(echo "$list" | grep -o 'https://[^<]*/InstallAssistant\.pkg' | sort -ru); do
	directory=${package#https://*/}
	info=$(echo "$list" | grep -o "https://[^<]*/${directory%/*}/[^<]*English\.dist" | head -n 1)
	[ -n "$info" ] || continue
	if curl -fsS "$info" | grep -A 1 '<key>VERSION</key>' | grep -qF "<string>$version</string>"; then
		url=$package
		break
	fi
done
if [ -z "$url" ]; then
	echo "error: Apple does not offer macOS $version" >&2
	exit 1
fi

mkdir -p "$output"
[ ! -e "$output/InstallAssistant.pkg" ] || exit 0
curl -f --retry 10 --retry-all-errors -C - -o "$output/InstallAssistant.pkg.partial" "$url"
mv "$output/InstallAssistant.pkg.partial" "$output/InstallAssistant.pkg"
