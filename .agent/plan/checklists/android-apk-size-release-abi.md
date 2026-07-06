# Checklist: android-apk-size-release-abi

> **Status:** 3/3 files done
> **Pattern:** universal Flutter APK includes repeated Flutter engine/app native libs for multiple ABIs
> **Correct pattern:** release APK ships arm64 native libs by default; use split-per-abi/AAB if broader device delivery is required

---

### ~~android/app/build.gradle.kts~~ ✅
- [x] Add a release-only ABI filter for `arm64-v8a`.
- [x] Add optimized ProGuard config reference matching the Yumzi release pattern.

---

### ~~android/app/proguard-rules.pro~~ ✅
- [x] Add project ProGuard rules file so release config has a stable local rules entry.

---

### ~~Verification~~ ✅
- [x] Run normal `fvm flutter build apk --release`.
- [x] Confirm generated APK size and ABI contents.
