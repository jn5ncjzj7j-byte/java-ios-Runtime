# MISG Java iOS Runtime

Experimental build project for Java 8, Java 17, and Java 21 JREs targeting iOS/iPadOS on Apple ARM64 devices.

## Targets

| Runtime | Java version | Platform | Architecture | Output |
|---|---:|---|---|---|
| Java 8 | 8 | Darwin / iOS | AArch64 / ARM64 | `misg-java8-ios-arm64.tar.xz` |
| Java 17 | 17 | Darwin / iOS | AArch64 / ARM64 | `misg-java17-ios-arm64.tar.xz` |
| Java 21 | 21 | Darwin / iOS | AArch64 / ARM64 | `misg-java21-ios-arm64.tar.xz` |

## Build Java 8

Open **Actions → Build Java 8 iOS Runtime → Run workflow**. The workflow uses the iOS ARM64 OpenJDK 8 build scripts and patches from `AngelAuraMC/angelauramc-openjdk-build`, pinned to a specific source commit. It installs XQuartz as a macOS cask and pre-installs `ldid`; the upstream build's internal Homebrew install is skipped to avoid attempting to install XQuartz as a formula. The result is checked for Java 8, Darwin, ARM64, and Mach-O architecture before it is uploaded as a workflow artifact.

## Build Java 17

Open **Actions → Build Java 17 iOS Runtime → Run workflow**.

The workflow uses the existing PojavLauncher multi-architecture OpenJDK build scripts and their Java 17 iOS patch set. The upstream source is pinned to commit `f3936fba6fcf14f45202c5dd8d2d8179dde051b2` for repeatability.

The build runs on a macOS runner, targets iOS ARM64, validates the JRE release metadata and Mach-O architecture, calculates SHA-256, and uploads the archive as a workflow artifact.

## Build Java 21

Open **Actions → Build Java 21 iOS Runtime → Run workflow**.

The workflow uses the existing PojavLauncher multi-architecture OpenJDK build scripts and their Java 21 iOS patch set as a starting point. The upstream source is pinned to commit `f3936fba6fcf14f45202c5dd8d2d8179dde051b2` for repeatability.

The workflow runs on a macOS runner, builds only the iOS ARM64 target, checks runtime metadata and Mach-O architecture, calculates SHA-256, and uploads the archive as a workflow artifact.

## Validation status

A successful GitHub Actions build is not proof that a JRE works on a physical iPad. Each runtime must still be installed and tested on an actual iOS/iPadOS device, followed by a Minecraft launch test. Java 8 is the next runtime being prepared; it is not available in the catalog until its build, release, and catalog validation are complete.

Test-candidate releases may be published to MISG-Resources after archive validation. Do not mark a runtime as generally verified until physical-device installation and Minecraft launch testing succeed.

Java 17 is published in MISG-Resources as a test candidate. Java 8 is the next build target and is built from the dedicated iOS patch set in `AngelAuraMC/angelauramc-openjdk-build`.

## Upstream

- PojavLauncherTeam/android-openjdk-build-multiarch
- OpenJDK source and iOS patches are supplied by the pinned upstream build repository.
