# Handoff: Refund Requests Feature

## Scope

- Completed the remaining Task 11 refund slice.
- Added `features/refunds` with separate data/domain/presentation ownership.
- Added Settings navigation entry for Refund Requests.
- Built list and detail screens with:
  - search
  - status tabs
  - summary cards
  - empty/retry state
  - detail loading shimmer
  - approve action
  - reject action with reject-reason sheet

## API Paths

- `GET /api/v1/provider/refund-requests`
- `GET /api/v1/provider/refund-requests/summary`
- `GET /api/v1/provider/refund-requests/reject-reasons`
- `GET /api/v1/provider/refund-requests/{id}`
- `POST /api/v1/provider/refund-requests/{id}/action`

## Key Files

- `lib/features/refunds/data/enum/`
- `lib/features/refunds/data/model/`
- `lib/features/refunds/data/repository/refunds_repo.dart`
- `lib/features/refunds/data/repository/refunds_repo_impl.dart`
- `lib/features/refunds/domain/service/refunds_service.dart`
- `lib/features/refunds/domain/service/refunds_service_impl.dart`
- `lib/features/refunds/domain/binding/refunds_binding.dart`
- `lib/features/refunds/presentation/controller/refunds_controller.dart`
- `lib/features/refunds/presentation/mixin/refund_action_mixin.dart`
- `lib/features/refunds/presentation/view/refund_requests_screen.dart`
- `lib/features/refunds/presentation/view/refund_request_detail_screen.dart`
- `test/features/refunds/refunds_api_integration_test.dart`

## Verification

- `fvm flutter test test/features/refunds/refunds_api_integration_test.dart` passed `3/3`.
- `fvm flutter test test/features/history/history_api_integration_test.dart test/features/history/history_screen_test.dart` passed `9/9`.
- `fvm flutter analyze` passed with no issues.
- `ruby -rjson -e 'ARGV.each { |path| JSON.parse(File.read(path)); puts "#{path}: OK" }' assets/languages/en.json assets/languages/ar.json` passed.
- `git diff --check -- lib/features/refunds lib/core/utils/endpoints.dart lib/core/helper/get_di.dart lib/features/settings assets/languages test/features/refunds` passed.

## Next

- Continue Task 12 Support/help decision.
- Current remaining checklist sections:
  - Support
  - Production Sweep
