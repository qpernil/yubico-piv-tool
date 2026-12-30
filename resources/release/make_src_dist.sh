#!/bin/bash
# Run from the project root. The Windows test build uses an empty version.
set -euo pipefail

version=${1:-}
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

# Windows builds depend on the generated parser and manual in the archive.
cmake -S . -B "$work/build"
cmake --build "$work/build"
for file in tool/cmdline.c tool/cmdline.h tool/yubico-piv-tool.1; do
    test -s "$file"
done

archive="yubico-piv-tool-$version.tar.gz"
tar --exclude=./README --exclude=./resources/release \
    --exclude=./.git --exclude=./.github --exclude=./.gitignore \
    --exclude=./build --exclude='./yubico-piv-tool-*.tar.gz' \
    --transform="s/^\\./yubico-piv-tool-$version/" -czf "$work/$archive" .
mv "$work/$archive" "$archive"
