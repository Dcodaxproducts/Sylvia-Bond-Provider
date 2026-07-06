# Checklist: home-dashboard-api

> **Status:** 5/5 files done
> **Pattern:** Replace static Home dashboard data with authenticated provider dashboard API.
> **Correct pattern:** `HomeController -> HomeService -> HomeRepo -> ApiClient`; service parses dashboard envelope; widgets read controller model only.

---

### test/features/home/home_api_integration_test.dart
- [x] Add failing tests for repo endpoint, service envelope parsing, and controller state.
- [x] Verify red with `fvm flutter test test/features/home/home_api_integration_test.dart`.

---

### lib/features/home/data/model/
- [x] Add focused files for `HomeDashboardModel`, `HomeProviderModel`, `HomeOperationalSummaryModel`, and `HomePerformanceModel`.
- [x] Keep `models.dart` as a barrel only.
- [x] Move static fallback data to `data/model/dummy/home_data.dart`.
- [x] Add `home_architecture_test.dart` to reject a revived `home_models.dart` dump file.

---

### lib/features/home/data/repository + domain/service + presentation/controller
- [x] Add `HomeRepo.getDashboard()` API-only pass-through.
- [x] Add `HomeService.getDashboard()` parser and dummy fallback.
- [x] Add `HomeController` loading state and dashboard getter.

---

### lib/features/home/domain/binding/home_binding.dart + lib/core/helper/get_di.dart
- [x] Register `HomeRepo`, `HomeService`, and `HomeController` with `Get.lazyPut`.
- [x] Add `HomeBinding()` to app DI before `DashboardBinding()`.

---

### lib/features/home/presentation + test/features/dashboard/dashboard_screen_test.dart
- [x] Wire `HomeScreen` and child widgets to controller-backed data.
- [x] Update dashboard widget test to inject a fake home controller/service.
- [x] Format changed Dart files and run home/dashboard/auth architecture regressions.
