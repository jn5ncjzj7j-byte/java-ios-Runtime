# MISG Java iOS Runtime

Experimental build project for a Java 21 JRE targeting iOS/iPadOS on Apple ARM64 devices.

## Target

- Java: 21
- Operating system: Darwin / iOS
- Architecture: AArch64 / ARM64
- Runtime type: JRE
- Output: `misg-java21-ios-arm64.tar.xz`

## Build

Open **Actions → Build Java 21 iOS Runtime → Run workflow**.

The workflow uses the existing PojavLauncher multi-architecture OpenJDK build scripts and their Java 21 iOS patch set as a starting point. The upstream source is pinned to commit `f3936fba6fcf14f45202c5dd8d2d8179dde051b2` for repeatability.

The workflow runs on a macOS runner, builds only the iOS ARM64 target, checks runtime metadata and Mach-O architecture, calculates SHA-256, and uploads the archive as a workflow artifact.

## Validation status

A successful GitHub Actions build is not proof that the JRE works on a physical iPad. The runtime must still be installed and tested on an actual iOS/iPadOS device, followed by a Minecraft launch test.

Do not publish an artifact to MISG-Resources or mark Java 21 as verified until device testing succeeds.

## Upstream

- PojavLauncherTeam/android-openjdk-build-multiarch
- OpenJDK source and iOS patches are supplied by the pinned upstream build repository.
