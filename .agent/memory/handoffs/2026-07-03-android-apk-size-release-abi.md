# Handoff: Android APK Size Release ABI

## Context

- User reported the release APK size was too large and pointed to `/Volumes/Data/WORK/WIseCodeX/yumzi/android/app/build.gradle.kts`.
- Existing provider release APK was `56M`.

## Evidence

- Provider universal APK included Flutter native libs for:
  - `arm64-v8a`
  - `armeabi-v7a`
  - `x86_64`
- Native `lib/` contents were about `56.6 MB` compressed/stored inside the APK.
- Assets were only about `1.4 MB` compressed.
- Yumzi APK was `17M` and effectively shipped Flutter engine/app libs only for `arm64-v8a`.

## Change

- Added release-only ABI filter in `android/app/build.gradle.kts`:
  - `arm64-v8a`
- Added optimized ProGuard file reference following Yumzi release pattern.
- Added `android/app/proguard-rules.pro` with the Yumzi SLF4J dontwarn rule.

## Verification

- Ran `fvm flutter build apk --release`.
- Build succeeded.
- Output: `build/app/outputs/flutter-apk/app-release.apk (21.5MB)`.
- `zipinfo` confirmed release APK now contains only `lib/arm64-v8a`.

## Tradeoff

- The normal release APK is now smaller and arm64-only.
- If product needs 32-bit Android or x86 emulator APKs, use split-per-ABI builds or remove/expand the release ABI filter.
