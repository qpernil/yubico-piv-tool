#!/bin/bash
# Stage unsigned binaries for make_installer.sh and make_universal_binaries.sh.
set -euo pipefail

if [[ $# != 4 || ( $1 != amd && $1 != arm ) ]]; then
    echo "Usage: $0 <amd|arm> <release version> <SO version> <source directory>" >&2
    exit 1
fi

arch=$1
version=$2
so_version=$3
source_dir=$4
stage="$PWD/yubico-piv-tool-$version-mac-$arch"
openssl=$(brew --prefix openssl@3)
zlib=$(brew --prefix zlib)
build=$(mktemp -d)
trap 'rm -rf "$build"' EXIT

# Keep the staging directory out of the runtime paths and pkg-config files.
cmake -S "$source_dir" -B "$build" -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_INSTALL_PREFIX=/usr/local -DCMAKE_INSTALL_RPATH=@loader_path/../lib \
    -DOPENSSL_ROOT_DIR="$openssl" -DZLIB_ROOT="$zlib"
cmake --build "$build"
DESTDIR="$stage" cmake --install "$build"

output="$stage/usr/local"
mkdir -p "$output/licenses"
cp "$source_dir/COPYING" "$output/licenses/yubico-piv-tool.txt"
cp "$zlib/LICENSE" "$output/licenses/zlib.txt"
cp "$openssl/LICENSE.txt" "$output/licenses/openssl.txt"
cd "$output"

# The installer recreates these symlinks after the architecture slices are merged.
for name in ykpiv ykcs11; do
    rm "lib/lib$name.$so_version.dylib" "lib/lib$name.dylib"
done

cp -R "$openssl/include/openssl" include/
cp "$zlib/include/zlib.h" "$zlib/include/zconf.h" include/
cp "$openssl/lib/libcrypto.3.dylib" "$zlib/lib/libz.1.dylib" lib/
for lib in libcrypto.3.dylib libz.1.dylib; do
    chmod +w "lib/$lib"
    install_name_tool -id "@loader_path/../lib/$lib" "lib/$lib"
done

# Homebrew aliases can differ from the install name recorded by the linker.
for file in bin/yubico-piv-tool "lib/libykpiv.$version.dylib" "lib/libykcs11.$version.dylib"; do
    deps=$(otool -L "$file" | tail -n +2 | awk '{print $1}')
    for dep in $deps; do
        case "$dep" in
            */libcrypto.3.dylib|*/libz.1.dylib)
                install_name_tool -change "$dep" "@loader_path/../lib/${dep##*/}" "$file" ;;
        esac
    done
    otool -L "$file" | grep -F '@loader_path/../lib/libcrypto.3.dylib'
done

for file in bin/yubico-piv-tool lib/*.dylib; do
    if otool -L "$file" | tail -n +2 | grep -E '/opt/homebrew/|/usr/local/|/usr/lib/libz[.]'; then
        echo "Unbundled dependency in $file" >&2
        exit 1
    fi
done
