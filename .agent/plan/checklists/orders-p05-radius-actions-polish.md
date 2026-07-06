# Checklist: orders-p05-radius-actions-polish

> **Status:** 4/4 steps done
> **Pattern:** match P-05 card radius and action-button geometry
> **Correct pattern:** cards use `AppRadius.r16`; process/details actions use fixed 52sp pill buttons with 16px text

---

### ~~test/features/orders/orders_screen_test.dart~~ ✅
- [x] Add assertions for medium card radius, fixed process/details action sizes, pill button shape, and Dashboard-composed no-overflow behavior.

---

### ~~lib/core/widgets/primary_button.dart~~ ✅
- [x] Extend `PrimaryButton` with optional style/text-style overrides so feature actions can still use the shared wrapper with exact local shape.

---

### ~~lib/features/orders/presentation/widgets~~ ✅
- [x] Set order/summary card radius to `AppRadius.r16`.
- [x] Set Process to a fixed `142.sp x 52.sp` `PrimaryButton` pill with `Process →`.
- [x] Set Details to a fixed `136.sp x 52.sp` light pill with `context.font16`.

---

### ~~verification~~ ✅
- [x] `dart format --page-width 110 lib/core/widgets/primary_button.dart lib/features/orders/presentation/widgets/assigned_order_card.dart lib/features/orders/presentation/widgets/orders_summary_grid.dart test/features/orders/orders_screen_test.dart`
- [x] `fvm flutter analyze`
- [x] `fvm flutter test test/features/orders/orders_screen_test.dart`
- [x] `fvm flutter test`
- [x] `fvm flutter build apk --debug`
- [x] `git diff --check`
- [x] `code-review-graph build`
