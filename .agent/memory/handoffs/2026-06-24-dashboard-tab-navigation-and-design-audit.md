# Handoff: Dashboard Tab Navigation And Design/API Audit

Date: 2026-06-24

## Summary

- Removed the route-style back button from `SettingsScreen`, which is a Dashboard tab body.
- Removed the dummy `DashboardBottomNav` from `CustomerReviewsScreen`, which is a Settings-pushed route.
- Added `docs/api/provider_design_gap_audit.md` with dummy actions, local-only screens, missing design screens, and dropdown/API source notes.
- Extended the audit with a production-readiness backlog for visible prototype UI such as static media upload, static offer selectors, static payout preview, local-only contact success, unsupported card payout method, wrong review response submit label, and fake/extra actions.
- Updated stale payout docs: live Swagger now exposes provider earnings summary/chart/ledger endpoints.

## Files Touched In This Pass

- `lib/features/settings/presentation/view/settings_screen.dart`
- `lib/features/ratings/presentation/view/customer_reviews_screen.dart`
- `test/features/settings/settings_screen_test.dart`
- `test/features/ratings/ratings_chat_screen_test.dart`
- `docs/api/provider_design_gap_audit.md`
- `docs/api/payouts_api.md`
- `.agent/context/registry.md`
- `.agent/memory/decisions.md`
- `.agent/memory/learning_log.md`
- `.agent/plan/checklists/dashboard-tab-navigation-and-design-audit.md`

## Verification

- Focused tests were updated first and failed before the implementation.
- `fvm dart format --page-width 110 lib/features/settings/presentation/view/settings_screen.dart lib/features/ratings/presentation/view/customer_reviews_screen.dart test/features/settings/settings_screen_test.dart test/features/ratings/ratings_chat_screen_test.dart` -> 0 changed.
- `fvm flutter test test/features/settings/settings_screen_test.dart --plain-name "dashboard settings tab renders the settings feature"` -> passed.
- `fvm flutter test test/features/ratings/ratings_chat_screen_test.dart --plain-name "customer reviews screen matches Ratings entry structure and opens routes"` -> passed.
- `fvm flutter analyze` -> no issues found.
- `fvm flutter test` -> 106 tests passed.
- `code-review-graph build` -> 99 files parsed, 516 nodes, 2115 edges.

## Next Recommended Work

1. Clear P0 prototype UI blockers before calling any flow production-ready.
2. Add a real edit-profile screen for `PATCH /api/v1/auth/me`.
3. Expand Business Info into the full Provider Profile design with category, address, hours, and fulfillment controls.
4. Wire Add Item/Create Offer submit only after their forms collect the backend-required DTO fields.
5. Plan chat separately against `/api/v1/chats...`.
