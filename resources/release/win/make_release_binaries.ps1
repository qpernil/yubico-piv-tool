if($args.length -lt 3)
{
    echo "Usage: ./make_release_binaries.ps1 <Win32|x64> <VCPKG_PATH> <SOURCE_DIR>"
    echo ""
    echo "Build the yubico-piv-tool release directory for the Windows installer."
    echo ""
    echo "   Win32                  builds using X86 architecture by adding '-A Win32' argument to the cmake command"
    echo "   x64                    builds using X64 architecture by adding '-A x64' argument to the cmake command"
    echo ""
    echo "   VCPKG_PATH             Absolute path to the directory where vcpkg.exe is located"
    echo "   SOURCE_DIR             Absolute path to the directory where the yubico-piv-tool source code is located"
    exit 1
}

$CMAKE_ARCH=$args[0]
$VCPKG_PATH=$args[1]
$SOURCE_DIR=$args[2]

if($CMAKE_ARCH -eq "Win32") {
    $ARCH="x86"
} else {
    $ARCH="x64"
}

$WIN_DIR = "$PSScriptRoot"
$BUILD_DIR="$WIN_DIR/build_release"
$RELEASE_DIR="$WIN_DIR/yubico-piv-tool-$ARCH"
$LICENSES_DIR="$RELEASE_DIR/licenses"

$ErrorActionPreference = "Stop"
$triplet = "$ARCH-windows"
$deps = "$VCPKG_PATH/installed/$triplet"
& "$VCPKG_PATH/vcpkg.exe" install "openssl:$triplet" "getopt:$triplet" "zlib:$triplet"
if ($LASTEXITCODE) { exit $LASTEXITCODE }

cmake -S "$SOURCE_DIR" -B "$BUILD_DIR" -A "$CMAKE_ARCH" -DVERBOSE_CMAKE=1 `
    -DCMAKE_INSTALL_PREFIX="$RELEASE_DIR" -DBUILD_TESTING=OFF `
    -DCMAKE_TOOLCHAIN_FILE="$VCPKG_PATH/scripts/buildsystems/vcpkg.cmake" `
    -DVCPKG_TARGET_TRIPLET="$triplet" `
    -DGETOPT_LIB_DIR="$deps/lib" -DGETOPT_INCLUDE_DIR="$deps/include"
if ($LASTEXITCODE) { exit $LASTEXITCODE }
cmake --build "$BUILD_DIR" -v --config Release --target install
if ($LASTEXITCODE) { exit $LASTEXITCODE }

# vcpkg has shipped zlib as both zlib1.dll and libz.dll.
foreach ($pattern in @("^libcrypto-.*[.]dll$", "^getopt[.]dll$", "^(libz|zlib1)[.]dll$")) {
    $dll = Get-ChildItem "$deps/bin" -File | Where-Object { $_.Name -match $pattern }
    if (@($dll).Count -ne 1) { throw "Expected one $pattern in $deps/bin" }
    Copy-Item $dll.FullName "$RELEASE_DIR/bin/"
}

New-Item -ItemType Directory -Force -Path $LICENSES_DIR | Out-Null
Copy-Item "$SOURCE_DIR/COPYING" "$LICENSES_DIR/yubico-piv-tool.txt"
Copy-Item "$deps/share/openssl/copyright" "$LICENSES_DIR/openssl.txt"
Copy-Item "$deps/share/getopt-win32/copyright" "$LICENSES_DIR/getopt.txt"
Copy-Item "$deps/share/zlib/copyright" "$LICENSES_DIR/zlib.txt"
Copy-Item -Recurse "$deps/include/openssl" "$RELEASE_DIR/include/"
Copy-Item "$deps/include/zlib.h","$deps/include/zconf.h" "$RELEASE_DIR/include/"
