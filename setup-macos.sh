#!/bin/sh
set -eu
[ "$(uname -s)" = Darwin ] || { echo '需要 macOS'; exit 1; }
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
archive=${1:-"$tmp/Mac.zip"}
if [ "$#" -eq 0 ]; then
    /usr/bin/curl -fL --retry 3 --proto '=https' 'https://github.com/SSWWAAme/campus-naiwa-cursor/releases/download/v1.1.0/campus-naiwa-cursor-macOS.zip' -o "$archive"
fi
actual=$(/usr/bin/shasum -a 256 "$archive" | awk '{print $1}')
[ "$actual" = '4167062a1cfd53502d37523e202dbc6c4216b946914923b22b2bc3f7ab311c3a' ] || { echo '下载文件未通过 SHA-256 校验'; exit 1; }
/usr/bin/ditto -x -k "$archive" "$tmp/files"
/bin/sh "$tmp/files/Mac（需要全部下载本文件夹）/install-macos.command"
