# Checklist: payouts-ui

> **Status:** 6/6 done
> **Pattern:** Dummy-data-first feature with `data/domain/presentation`, route screens from Settings, and practical form widgets.
> **Reference:** `Gift shop/Payout.png`

---

### ~~test/features/payouts/payouts_screen_test.dart~~ ✅
- [x] Add red tests for architecture scaffold, controller dummy state, Earnings route, Payout Methods route, Request Payout route, and Settings row navigation.

---

### ~~lib/features/payouts/data + domain + controller~~ ✅
- [x] Add payout enums/models/dummy data, empty repo, service, binding, and `PayoutsController` without Flutter UI primitives.

---

### ~~lib/features/payouts/presentation/widgets~~ ✅
- [x] Add reusable payout cards, status badge, chart, method tiles, method selector, and form widgets using tokens/app wrappers.

---

### ~~lib/features/payouts/presentation/view~~ ✅
- [x] Add `EarningsScreen`, `PayoutMethodsScreen`, `AddPayoutMethodScreen`, `RequestPayoutScreen`, and result screen route.

---

### ~~lib/features/settings + DI~~ ✅
- [x] Register `PayoutsBinding` and wire Settings `earnings` / `payout_methods` rows with `AppNav.push`.

---

### ~~docs/translations/verification~~ ✅
- [x] Add payout translation keys, `docs/api/payouts_api.md`, registry/decision/learning/handoff updates, then run format/analyze/tests/CRG.
