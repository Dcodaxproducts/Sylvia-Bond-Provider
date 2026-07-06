# Checklist: dashboard-tab-navigation-and-design-audit

> **Status:** 5/5 files done
> **Problem:** Dashboard tab bodies contain route-style navigation affordances, Ratings review route contains a dummy bottom nav, and the design/API readiness state needs a clear audit.
> **Correct pattern:** Dashboard owns the only bottom nav. Dashboard tab bodies do not show back buttons. Pushed routes can keep route headers/back buttons. Dummy/no-op actions and API gaps must be documented before more integration work.

---

### ~~test/features/settings/settings_screen_test.dart~~ ✅
- [x] Add red test assertion that Settings tab rendered inside Dashboard has no back button.

---

### ~~test/features/ratings/ratings_chat_screen_test.dart~~ ✅
- [x] Update red test assertion: Customer Reviews route must not render the dummy dashboard bottom nav.

---

### ~~lib/features/settings/presentation/view/settings_screen.dart~~ ✅
- [x] Remove the tab-level `BackButton` from Settings tab header.

---

### ~~lib/features/ratings/presentation/view/customer_reviews_screen.dart~~ ✅
- [x] Remove `DashboardBottomNav`/`DashboardData` imports and `bottomNavigationBar`.
- [x] Adjust bottom padding because there is no fake nav to clear.

---

### ~~Design/API Audit~~ ✅
- [x] Inspect local design frames and implemented route/view files.
- [x] Cross-check local API docs and live Swagger for dropdown/backing endpoint needs.
- [x] Report dummy buttons, dummy screens/no-API areas, missing screens, and dropdown sources/values.
- [x] Run format, analyzer, focused tests, full tests, and graph build.
