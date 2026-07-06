# Handoff: Orders P-05 Action Size And Details Background

## Scope

Corrected Process and Details action geometry after measuring the local P-05 reference.

## Completed

- Process action changed from `142.sp x 52.sp` to `123.sp x 43.sp`.
- Details action changed from `136.sp x 52.sp` to `112.sp x 43.sp`.
- Details action now uses explicit `Color(0xFFF1F5F9)` background.
- Widget test now asserts both sizes and the Details fill color.

## Verification

- `dart format --page-width 110 lib/features/orders/presentation/widgets/assigned_order_card.dart test/features/orders/orders_screen_test.dart` — passed
- `fvm flutter test test/features/orders/orders_screen_test.dart` — passed, 5 tests
- `fvm flutter analyze` — passed
- `fvm flutter test` — passed, 24 tests
- `fvm flutter build apk --debug` — passed
- `git diff --check` — passed
- `code-review-graph build` — passed

## Notes

- Existing iOS CocoaPods/SPM migration warning still appears.
- Existing Android Kotlin Gradle Plugin future-compatibility warning still appears.
