#!/usr/bin/env bash
# Builds the postcards into build/.   BLOOD_SRC=<a checkout of github.com/anomalyco/blood, for its renderer> ./build.sh
# Linux needs clang 18 or newer (BLOOD_CC), wgpu-native v29, a Vulkan driver (Mesa's software one will do), and the headers of FreeType, HarfBuzz,
# Fontconfig, xkbcommon, Wayland, XCB and its RandR part. EXAMPLE_CFLAGS and EXAMPLE_LDFLAGS say where, for any the system doesn't have. macOS needs Xcode's command line tools.
set -euo pipefail
cd "$(dirname "$0")"; ui="${BLOOD_SRC:?a checkout of github.com/anomalyco/blood}/pkg/ui"; cc="${BLOOD_CC:-clang}"; mkdir -p build
[ ! -e ../list.blood ] || { mkdir -p man; cp ../*.blood man/; }  # Man UI itself, one folder up
blood build postcards --emit staticlib --emit-header build/postcards.h -o build/libpostcards.a
if [ "$(uname)" = Darwin ]; then
  "$cc" -std=gnu23 -fobjc-arc -O2 -Ibuild -I"$ui" -I"$ui/mac" main.c "$ui"/mac/{shell_mac,metal_mac,a11y_mac}.m build/libpostcards.a -o build/postcards \
    $(printf -- '-framework %s ' AppKit Metal QuartzCore CoreText CoreGraphics ImageIO UniformTypeIdentifiers Carbon CoreVideo IOSurface)
else
  "$cc" -std=c23 -O2 ${EXAMPLE_CFLAGS:-} -Ibuild -I"$ui" -I"$ui/linux" -I"$ui/linux/third_party" -I"$ui/mac" -I/usr/include/freetype2 -I/usr/include/harfbuzz \
    main.c "$ui"/linux/{shell,wgpu,text,a11y,protocols}_linux.c \
    build/libpostcards.a -o build/postcards ${EXAMPLE_LDFLAGS:-} -lwgpu_native -lharfbuzz -lfontconfig -lfreetype -lxkbcommon -lwayland-client -lxcb -lxcb-randr -lm -lpthread
fi
echo "$PWD/build/postcards"
