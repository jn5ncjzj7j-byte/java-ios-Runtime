#!/usr/bin/env bash
set -euo pipefail

REPO="https://github.com/KhronosGroup/SPIRV-Cross.git"
REF="${SPIRV_CROSS_REF:-41c2648c7d1d45b9c97922af2f6ad75e26802c29}"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OUT="$ROOT/lwjgl-ios-build/Runtime/Frameworks/libspirv-cross.dylib"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

command -v cmake >/dev/null
command -v ninja >/dev/null

git init "$WORK/src"
git -C "$WORK/src" remote add origin "$REPO"
git -C "$WORK/src" fetch --depth 1 origin "$REF"
git -C "$WORK/src" checkout --detach FETCH_HEAD

cmake -S "$WORK/src" -B "$WORK/build" -G Ninja \
  -DCMAKE_SYSTEM_NAME=iOS \
  -DCMAKE_OSX_ARCHITECTURES=arm64 \
  -DCMAKE_OSX_DEPLOYMENT_TARGET=14.0 \
  -DCMAKE_BUILD_TYPE=Release \
  -DSPIRV_CROSS_SHARED=ON \
  -DSPIRV_CROSS_STATIC=OFF \
  -DSPIRV_CROSS_CLI=OFF \
  -DSPIRV_CROSS_ENABLE_TESTS=OFF \
  -DBUILD_SHARED_LIBS=OFF

cmake --build "$WORK/build" --target spirv-cross-c-shared -j"$(sysctl -n hw.ncpu)"

BUILT="$(find "$WORK/build" -name 'libspirv-cross-c-shared*.dylib' -print -quit)"
test -n "$BUILT"
lipo "$BUILT" -verify_arch arm64
symbols="$(nm -gU "$BUILT")"
case "$symbols" in *" _spvc_context_create"*) ;; *) echo "Missing spvc_context_create"; exit 1 ;; esac

mkdir -p "$(dirname "$OUT")"
cp "$BUILT" "$OUT"
install_name_tool -id "@rpath/$(basename "$OUT")" "$OUT"
printf "%s\n" "$REF" > "$OUT.source"
