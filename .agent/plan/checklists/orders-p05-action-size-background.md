# Checklist: orders-p05-action-size-background

> **Status:** 3/3 steps done
> **Pattern:** use measured P-05 action geometry
> **Correct pattern:** Process `123.sp x 43.sp`; Details `112.sp x 43.sp` with `#F1F5F9` background

---

### ~~test/features/orders/orders_screen_test.dart~~ ✅
- [x] Add regression expectations for measured Process/Details sizes and Details background fill.

---

### ~~lib/features/orders/presentation/widgets/assigned_order_card.dart~~ ✅
- [x] Change Process outer/style size from `142.sp x 52.sp` to `123.sp x 43.sp`.
- [x] Change Details outer/style size from `136.sp x 52.sp` to `112.sp x 43.sp`.
- [x] Set Details background to explicit `Color(0xFFF1F5F9)`.

---

### ~~verification~~ ✅
- [x] `dart format --page-width 110 lib/features/orders/presentation/widgets/assigned_order_card.dart test/features/orders/orders_screen_test.dart`
- [x] `fvm flutter test test/features/orders/orders_screen_test.dart`
- [x] `fvm flutter analyze`
- [x] `fvm flutter test`
- [x] `fvm flutter build apk --debug`
- [x] `git diff --check`
- [x] `code-review-graph build`
