# Checklist: profile-avatar-picker-upload

> **Status:** 5/5 files/groups done
> **Pattern:** tap avatar -> pick source -> upload provider avatar -> PATCH auth profile
> **Correct pattern:** UI owns picker/sheet, Uploads owns storage API, Profile owns auth/me update

---

### ~~Tests~~ ✅
- [x] Add widget test proving avatar tap opens source sheet.
- [x] Add upload API/service/controller tests for presigned/bytes/complete flow.

---

### ~~Uploads Feature~~ ✅
- [x] Add `features/uploads` data/domain/presentation layers.
- [x] Add upload folder enum and focused request/response/file models.
- [x] Register `UploadsBinding` in DI.

---

### ~~Profile UI~~ ✅
- [x] Add static `.show()` avatar source sheet.
- [x] Make `ProfileAvatarPicker` tappable.
- [x] Wire `EditProfileScreen` camera/gallery selection through `UploadsController` and `ProfileController`.

---

### ~~Platform~~ ✅
- [x] Add `image_picker` dependency.
- [x] Add iOS camera/photo usage strings.

---

### ~~Verification~~ ✅
- [x] `dart format --page-width 110` changed Dart files.
- [x] Focused Flutter tests pass.
- [x] `fvm flutter analyze` passes.
