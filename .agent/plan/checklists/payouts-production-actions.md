# Checklist: payouts-production-actions

> **Status:** 6/6 groups done
> **Pattern:** production-ready payout API/UI wiring with controller-owned state and widget-owned form primitives
> **Correct pattern:** `PayoutsController -> PayoutsService -> PayoutsRepo -> ApiClient`, no dummy submit paths, successful empty backend data stays empty

---

### ~~Tests~~ ✅
- [x] Add red tests for parallel payout load and partial success.
- [x] Add red tests for earnings summary/chart/ledger endpoints and parsing.
- [x] Add red tests for request payout preview on amount/method changes.
- [x] Add red tests for saved payout method detail/actions.
- [x] Add red test for result `view_payout_history` route.

---

### ~~Data And Repository~~ ✅
- [x] Add provider earnings endpoints to `Endpoints`.
- [x] Add focused earnings summary/chart/ledger models and query models.
- [x] Add payout repo methods for earnings summary/chart/ledger.
- [x] Keep repository APIs primitive/map-only.

---

### ~~Service~~ ✅
- [x] Parallelize summary/history/methods/earnings reads with partial success.
- [x] Parse earnings summary into payout balances/metrics.
- [x] Parse earnings chart into `PayoutChartPointModel`.
- [x] Parse earnings ledger into plain ledger models.
- [x] Keep payout history fallback separate from earnings chart fallback.

---

### ~~Controller~~ ✅
- [x] Add preview state/loading and preview action.
- [x] Add method detail loading/state.
- [x] Add set-default, verify, metadata update, and delete/deactivate actions.
- [x] Keep large-controller concerns split into mixins.

---

### ~~UI~~ ✅
- [x] Render backend payout preview values in `RequestPayoutForm`.
- [x] Open payout method detail from method tiles.
- [x] Add metadata-only edit/default/verify/delete/deactivate controls.
- [x] Route payout result history action to `PayoutHistoryScreen`.

---

### ~~Verification And Docs~~ ✅
- [x] Update `docs/api/payouts_api.md`.
- [x] Update registry/decisions/learning/handoff.
- [x] Run payout tests.
- [x] Run `fvm flutter analyze`.
