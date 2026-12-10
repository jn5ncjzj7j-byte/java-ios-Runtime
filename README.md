# MISG Java iOS Runtime

Experimental build project for Java 8, Java 17, and Java 21 JREs targeting iOS/iPadOS on Apple ARM64 devices.

## Targets

| Runtime | Java version | Platform | Architecture | Output |
|---|---:|---|---|---|
| Java 8 | 8 | Darwin / iOS | AArch64 / ARM64 | `misg-java8-ios-arm64.tar.xz` |
| Java 17 | 17 | Darwin / iOS | AArch64 / ARM64 | `misg-java17-ios-arm64.tar.xz` |
| Java 21 | 21 | Darwin / iOS | AArch64 / ARM64 | `misg-java21-ios-arm64.tar.xz` |

## Build Java runtimes

Use **Actions → Build Java 8/17/21 iOS Runtime → Run workflow**. Each workflow builds a Darwin ARM64 runtime and validates its release metadata and Mach-O architecture before uploading an artifact.

## Build LWJGL 3.4.3 for iOS ARM64

Use **Actions → Build LWJGL 3.4.3 iOS ARM64 → Run workflow**.

The workflow uses the iOS-specific native build script from [FlameLauncher-SDL3](https://github.com/FlameLaunchers/FlameLauncher-SDL3), pinned to commit `26baafb37b72bf2dc025f7ea225b5d52d4a9d56c`. It builds the iOS ARM64 native libraries from LWJGL 3.4.3 source and assembles the matching platform-independent Java binding JARs from Maven Central.

The artifact contains:
- iOS ARM64 native libraries: `liblwjgl.dylib`, `liblwjgl_opengl.dylib`, `liblwjgl_stb.dylib`, `liblwjgl_tinyfd.dylib`, `liblwjgl_vma.dylib`, and `liblwjgl_nanovg.dylib`.
- Shader dependencies: `libshaderc.dylib`, `libspirv-cross.dylib`, and `libSPIRV-Tools.dylib`.
- LWJGL 3.4.3 Java modules, including SDL, Vulkan, OpenGL, OpenAL, and the other listed bindings.
- SHA-256 checksums.

Important: this is a native build artifact, not proof of physical-device compatibility. The 3.4.3 VMA and NanoVG JNI libraries are compiled from the matching LWJGL 3.4.3 source; they must not be substituted with older 3.4.1 binaries. SDL3 and FreeType are separate runtime dependencies supplied by the launcher integration. The Java JARs and native libraries still need to match the exact Minecraft version metadata and the app's iOS SDL/renderer integration before gameplay can be considered verified. Keep the 3.3.3 and 3.4.1 stacks isolated.

## Validation status

A successful GitHub Actions build is not proof that a JRE or LWJGL works on a physical iPad. Each runtime must still be installed and tested on an actual iOS/iPadOS device, followed by a Minecraft launch test. Do not mark a runtime as generally verified until physical-device installation and Minecraft launch testing succeed.

## Upstream

- [PojavLauncherTeam/android-openjdk-build-multiarch](https://github.com/PojavLauncherTeam/android-openjdk-build-multiarch)
- [AngelAuraMC/angelauramc-openjdk-build](https://github.com/AngelAuraMC/angelauramc-openjdk-build)
- [LWJGL/lwjgl3](https://github.com/LWJGL/lwjgl3)
- [FlameLaunchers/FlameLauncher-SDL3](https://github.com/FlameLaunchers/FlameLauncher-SDL3)


## Build performance

The LWJGL workflow caches its iOS native outputs, SPIR-V dependencies, downloaded Java binding JARs, and Homebrew bottles. Subsequent runs with the same pinned upstream sources reuse those outputs and skip the expensive native compilation steps. Changes to this README no longer trigger a native rebuild; use the workflow's manual dispatch or change its build workflow to start one.

The first run after enabling the cache still has to populate it. A cache hit is only accepted when the required files are present, and the packaging step continues to validate architectures and required shader symbols.


## LWJGL 3.4.3 native ABI matching

The iOS workflow builds the VMA and NanoVG JNI libraries from the same LWJGL 3.4.3 source tag as the Java modules. SPIRV-Cross is fetched by immutable commit `41c2648c7d1d45b9c97922af2f6ad75e26802c29` rather than tracking `main`, so cached and newly built shader dependencies use a reproducible source revision. It validates representative JNI exports before packaging. The Amethyst build consumes these 3.4.3 libraries from the downloaded runtime archive and no longer copies the 3.4.1 VMA or NanoVG JNI libraries into the 3.4.3 directory. SDL3 and FreeType remain separate shared dependencies supplied by the existing launcher framework bundle.

A successful compile and symbol check do not establish that every Minecraft renderer or mod works. Vulkan initialization, shader compilation, mod-loader startup, and physical iPad gameplay still require device testing.
