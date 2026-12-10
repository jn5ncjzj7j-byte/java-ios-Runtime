#!/usr/bin/env bash
set -euo pipefail

REF="${LWJGL_REF:-3.4.3}"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OUT="$ROOT/lwjgl-ios-build/Runtime/Frameworks343"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

SDK="$(xcrun --sdk iphoneos --show-sdk-path)"
JH="${JAVA_HOME:-$(/usr/libexec/java_home 2>/dev/null || true)}"
test -f "$JH/include/jni.h"

git clone --depth 1 --branch "$REF" https://github.com/LWJGL/lwjgl3.git "$WORK/lwjgl3"
M="$WORK/lwjgl3/modules/lwjgl"
CORE="$M/core/src/main/c"
mkdir -p "$OUT" "$WORK/vma" "$WORK/nanovg"

COMMON=(
  -O2
  -fPIC
  -DNDEBUG
  -DLWJGL_MACOS
  -DLWJGL_arm64
  -target arm64-apple-ios14.0
  -isysroot "$SDK"
  -Wno-everything
  "-I$JH/include"
  "-I$JH/include/darwin"
  "-I$CORE"
  "-I$CORE/macos"
)

for src in "$M"/vma/src/generated/c/*.cpp; do
  name="$(basename "${src%.cpp}")"
  clang++ -std=c++20 "${COMMON[@]}" \
    -I"$M/vma/src/main/c" \
    -I"$M/vulkan/src/main/c" \
    -c "$src" -o "$WORK/vma/$name.o"
done

clang++ -dynamiclib -o "$OUT/liblwjgl_vma.dylib" "$WORK"/vma/*.o \
  -target arm64-apple-ios14.0 -isysroot "$SDK" \
  -install_name @rpath/liblwjgl_vma.dylib

for src in "$M"/nanovg/src/generated/c/*.c; do
  name="$(basename "${src%.c}")"
  clang -c -ObjC "${COMMON[@]}" \
    -I"$M/nanovg/src/main/c" \
    -I"$M/stb/src/main/c" \
    "$src" -o "$WORK/nanovg/$name.o"
done

clang -dynamiclib -o "$OUT/liblwjgl_nanovg.dylib" "$WORK"/nanovg/*.o \
  -target arm64-apple-ios14.0 -isysroot "$SDK" \
  -install_name @rpath/liblwjgl_nanovg.dylib

for lib in liblwjgl_vma.dylib liblwjgl_nanovg.dylib; do
  test -s "$OUT/$lib"
  lipo "$OUT/$lib" -verify_arch arm64
  file "$OUT/$lib"
done

printf "%s\n" "$REF" > "$OUT/liblwjgl_vma.dylib.source"
printf "%s\n" "$REF" > "$OUT/liblwjgl_nanovg.dylib.source"

vma_symbols="$(nm -gU "$OUT/liblwjgl_vma.dylib")"
case "$vma_symbols" in *" _Java_org_lwjgl_util_vma_Vma_nvmaCreateAllocator"*) ;; *) echo "Missing LWJGL 3.4.3 VMA JNI entry point"; exit 1 ;; esac
case "$vma_symbols" in *" _Java_org_lwjgl_util_vma_Vma_nvmaDestroyAllocator"*) ;; *) echo "Missing LWJGL 3.4.3 VMA destroy entry point"; exit 1 ;; esac

nanovg_symbols="$(nm -gU "$OUT/liblwjgl_nanovg.dylib")"
case "$nanovg_symbols" in *" _Java_org_lwjgl_nanovg_NanoVG_nnvgBeginFrame"*) ;; *) echo "Missing LWJGL 3.4.3 NanoVG JNI entry point"; exit 1 ;; esac
case "$nanovg_symbols" in *" _Java_org_lwjgl_nanovg_NanoSVG_nnsvgParse"*) ;; *) echo "Missing LWJGL 3.4.3 NanoSVG JNI entry point"; exit 1 ;; esac
