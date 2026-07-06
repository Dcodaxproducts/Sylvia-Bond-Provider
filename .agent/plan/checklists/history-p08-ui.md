# Checklist: history-p08-ui

> **Status:** 7/7 files done
> **Pattern:** P-08 dummy-data-first route feature for order history and analytics
> **Correct pattern:** `history` owns data/domain/presentation, Home pushes route through `AppNav`, controllers keep plain state only

---

### ~~test/features/history/history_screen_test.dart~~ ✅
- [x] Add red tests for history layer scaffold, Home See All navigation, order history screen, analytics screen, and controller filtering.

---

### ~~lib/features/history/data~~ ✅
- [x] Add P-08 history status enum, models, dummy data, and no-backend repository scaffold.

---

### ~~lib/features/history/domain~~ ✅
- [x] Add service and binding, then register `HistoryBinding` in `core/helper/get_di.dart`.

---

### ~~lib/features/history/presentation/controller~~ ✅
- [x] Add `HistoryController` with plain data/filter state only; no Flutter UI primitives.

---

### ~~lib/features/history/presentation/view + widgets~~ ✅
- [x] Build `OrderHistoryPerformanceScreen` and `PerformanceAnalyticsScreen` with extracted widgets and outline-card styling.

---

### ~~lib/features/dashboard + translations~~ ✅
- [x] Wire Home `See All` to `AppNav.push(const OrderHistoryPerformanceScreen())` and add en/ar strings.

---

### ~~docs + verification~~ ✅
- [x] Add `docs/api/history_api.md`, update registry/decisions/learning log/handoff, format, analyze, tests, diff check, and CRG build.
