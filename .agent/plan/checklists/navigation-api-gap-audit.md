# Checklist: navigation-api-gap-audit

> **Status:** 3/3 tasks done
> **Scope:** Check wrong/missing navigation against current app routes and live Swagger APIs.
> **Correct pattern:** A visible row/button either routes to a real screen, calls a real API-backed action, or is removed/disabled with a clear product decision.

---

### ~~Current Navigation Audit~~ ✅
- [x] Check Settings item IDs and `_openItem` route map.
- [x] Check visible no-op controls in Home, Orders, History, Ratings, Payouts, and Settings.
- [x] Confirm Profile currently routes to notification preferences.

---

### ~~Live API Audit~~ ✅
- [x] Refresh `https://gift.dcodax.net/docs-json`.
- [x] Map available profile, notifications, orders, refunds, payouts, reviews, chat, upload, items, and offers APIs.
- [x] Record fields/enums that affect missing screens.

---

### ~~Documentation~~ ✅
- [x] Create `docs/api/navigation_api_gap_audit.md`.
- [x] Write recommended implementation order.
