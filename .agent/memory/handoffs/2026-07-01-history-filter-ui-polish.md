# Handoff: History Filter UI Polish

## Scope

- Moved `HistoryOrderFilters` to the top of `OrderHistoryPerformanceScreen`.
- Changed the date range and sort controls from large full-width controls into compact horizontal pills.
- Set history sort dropdown menu/field colors explicitly from theme to avoid dark-on-dark visibility.
- Added widget-test contract checks for filter position and compact control height.

## Verification

- `fvm flutter test test/features/history/history_api_integration_test.dart test/features/history/history_screen_test.dart` passed `9/9`.
- `fvm flutter analyze` passed with no issues.
- `git diff --check` passed.
