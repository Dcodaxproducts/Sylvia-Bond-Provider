# Checklist: full-provider-feature-api-ui-audit

> **Status:** 6/6 phases done
> **Scope:** Re-audit every active provider app feature against live Swagger, current UI screens, and actual wired user actions.
> **Correct pattern:** Separate API existence, app layer existence, and visible UI action wiring. Do not count a feature complete unless the real screen path calls the API or the gap is documented.

---

### ~~Live API Inventory~~ ✅
- [x] Refresh `https://gift.dcodax.net/docs-json` and cross-check with `http://167.253.157.71:3000/docs-json`.
- [x] Group provider/auth/chat/upload endpoints by app feature.
- [x] Record unsupported or admin-only endpoints separately.

---

### ~~Active Feature Inventory~~ ✅
- [x] List active feature folders and route screens.
- [x] Record each feature's repo/service/controller files.
- [x] Identify inactive/inherited docs that do not belong to current provider app scope.

---

### ~~Feature-by-Feature Audit~~ ✅
- [x] Auth and splash/session.
- [x] Categories/business categories.
- [x] Dashboard/Home.
- [x] Items/Inventory.
- [x] Offers.
- [x] Orders and History/Analytics.
- [x] Ratings/Reviews/Chat.
- [x] Payouts/Earnings.
- [x] Settings/Profile/Business Info.
- [x] Language/Theme/local-only support features.

---

### ~~UI Action Audit~~ ✅
- [x] List no-op buttons.
- [x] List local-only submit actions.
- [x] List dummy/static controls that look interactive.
- [x] List missing screens/actions required by live APIs.

---

### ~~Documentation Updates~~ ✅
- [x] Update `docs/api/provider_design_gap_audit.md`.
- [x] Create or refresh app-wide audit doc if the findings are too large for the gap audit.
- [x] Update stale per-feature docs/checklists where surfaced during the audit.

---

### ~~Handoff~~ ✅
- [x] Write handoff with next implementation order.
- [x] Verify no stale claims remain in docs/checklists.
