# Checklist: orders-p05-reference-polish

> **Status:** 5/5 steps done
> **Pattern:** match `Gift shop/📑 P-05_ View Assigned Orders.png` instead of screenshot-only approximation
> **Correct pattern:** compact no-check status chips, all assigned orders visible in the initial list, order cards with non-overflowing actions, product-like thumbnails, and full verification

---

### ~~test/features/orders/orders_screen_test.dart~~ ✅
- [x] Add failing expectations for initial all-order list, compact chips without checkmarks, process button sizing/text order, and no layout exception.

---

### ~~lib/features/orders/data + assets~~ ✅
- [x] Add product-like order thumbnail assets and point dummy order data at them.

---

### ~~lib/features/orders/presentation/widgets~~ ✅
- [x] Tune header, chips, summary cards, order cards, avatar row, and action buttons to the reference.

---

### ~~assets/languages~~ ✅
- [x] Align title/action text with the reference and keep JSON valid.

---

### ~~verification + docs~~ ✅
- [x] Format, analyze, run focused/full tests, build APK, diff check, graph build, and update learning/handoff.

## Verification

- [x] `fvm flutter pub get`
- [x] `dart format --page-width 110 lib/core/widgets/app_image.dart lib/core/utils/images.dart lib/features/orders test/features/orders/orders_screen_test.dart`
- [x] `jq empty assets/languages/en.json assets/languages/ar.json`
- [x] `fvm flutter analyze`
- [x] `fvm flutter test test/features/orders/orders_screen_test.dart`
- [x] `fvm flutter test`
- [x] `fvm flutter build apk --debug`
- [x] `git diff --check`
- [x] `code-review-graph build`
