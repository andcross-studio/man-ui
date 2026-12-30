#!/bin/bash
# Everything: the types, the tests, and the example, built and drawn into build/postcards.png. ./test.sh quick leaves the example out.
# The example needs what the README lists under "Try it". It fetches Blood's source and the font Inter, and on Linux wgpu-native, once.
set -euo pipefail
cd "$(dirname "$0")"
want=$(cat .blood-version); have=$(blood --version 2>/dev/null | awk 'NR == 1 { print $2 }')
[ "$have" = "$want" ] || { echo "test.sh: this needs Blood $want (https://github.com/anomalyco/blood/releases), and blood here is ${have:-missing}" >&2; exit 2; }
blood check
blood test
[ "${1:-}" != quick ] || { echo "all is well, without the example"; exit 0; }

mkdir -p build
[ -d "build/blood-$want" ] || git clone -q --depth 1 --branch "v$want" https://github.com/anomalyco/blood "build/blood-$want"
[ -d build/inter ] || { curl -fsSL -o build/inter.zip https://github.com/rsms/inter/releases/download/v4.1/Inter-4.1.zip; unzip -q build/inter.zip -d build/inter; }
if [ "$(uname)" = Linux ]; then
    wgpu=$PWD/build/wgpu
    [ -d "$wgpu" ] || { curl -fsSL -o build/wgpu.zip https://github.com/gfx-rs/wgpu-native/releases/download/v29.0.1.1/wgpu-linux-x86_64-release.zip; unzip -q build/wgpu.zip -d "$wgpu"; }
    export EXAMPLE_CFLAGS="-DUI_LINUX_HAS_WGPU=1 -I$wgpu/include $(pkg-config --cflags freetype2 harfbuzz fontconfig)" EXAMPLE_LDFLAGS="-L$wgpu/lib -Wl,-rpath,$wgpu/lib"
    export BLOOD_CC="${BLOOD_CC:-clang-19}"
fi
BLOOD_SRC="$PWD/build/blood-$want" example/build.sh
rm -f build/postcards.png
FONTS="$PWD/build/inter/extras/ttf" example/build/postcards --picture build/postcards.png
file build/postcards.png | grep "PNG image"
echo "all is well"
