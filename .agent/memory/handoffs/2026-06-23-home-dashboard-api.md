# Handoff: Home Dashboard API

**Date:** 2026-06-23
**Scope:** Wire approved provider dashboard API into Home tab.

## Done

- Added `test/features/home/home_api_integration_test.dart` with TDD coverage for:
  - `HomeRepoImpl.getDashboard()` calling `Endpoints.providerDashboard`.
  - `HomeServiceImpl.getDashboard()` parsing provider dashboard envelope.
  - `HomeController.loadDashboard()` exposing loading state and loaded dashboard data.
- Added Home feature API layer:
  - `lib/features/home/data/repository/home_repo.dart`
  - `lib/features/home/data/repository/home_repo_impl.dart`
  - `lib/features/home/domain/service/home_service.dart`
  - `lib/features/home/domain/service/home_service_impl.dart`
  - `lib/features/home/presentation/controller/home_controller.dart`
  - `lib/features/home/domain/binding/home_binding.dart`
- Updated `lib/core/helper/get_di.dart` to register `HomeBinding()` before `DashboardBinding()`.
- Added focused Home model files and kept `lib/features/home/data/model/models.dart` as a barrel only.
- Moved Home fallback data to `lib/features/home/data/model/dummy/home_data.dart`.
- Added `test/features/home/home_architecture_test.dart` to guard the focused model structure.
- Updated Home widgets to read `HomeController` data:
  - Header business name.
  - Operational summary metric cards.
  - Performance chart labels/values.
  - Recent orders / empty state.
- Updated dashboard-dependent widget tests to inject fake Home service instead of touching real API.

## Verification

- `fvm flutter analyze` -> passed.
- `fvm flutter test test/features/home/home_api_integration_test.dart test/features/dashboard/dashboard_screen_test.dart test/features/auth/auth_architecture_test.dart test/features/auth/provider_auth_flow_test.dart test/features/orders/orders_screen_test.dart test/features/history/history_screen_test.dart test/features/settings/settings_screen_test.dart` -> passed.

## Current Account

- Use `shafiquecbl@gmail.com` and the QA password from the project owner for authenticated provider testing.
- Do not store tokens in docs. Login to generate a fresh bearer token.

## Next

- Phase 4 signup categories can be wired if signup needs real category lookup next.
- Or continue forward to Items / Inventory API now that login and Home dashboard are authenticated.
