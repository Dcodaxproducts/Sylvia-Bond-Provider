# Checklist: dashboard-offers-business-info-polish

> **Status:** 7/7 tasks done
> **Scope:** Dashboard tab spacing/header polish, Offers empty/FAB behavior, Business Info re-approval warning/logout, and real API reseeding.

---

### Task 1: Plan Tracker
- [x] Create plan/checklist docs.

---

### Task 2: Red Tests
- [x] Add failing tests for Home spacing, shared notification headers, Offers empty/FAB behavior, and Business Info confirmation/logout.

---

### Task 3: Shared Dashboard Notification Header
- [x] Add shared notification button/header widgets.
- [x] Apply to Home, Items, Orders, Offers, and Settings tab app bars.

---

### Task 4: Home Spacing
- [x] Reduce Home metric-grid to performance-card vertical gap.

---

### Task 5: Offers Empty State And FAB
- [x] Move create action to FAB when visible offers exist.
- [x] Show empty state with create action when no offers are visible.

---

### Task 6: Business Info Approval Warning
- [x] Confirm before PATCH.
- [x] On successful update, clear local session and navigate to Login.

---

### Task 7: Backend Seed
- [x] Login with QA provider.
- [x] Create inventory items.
- [x] Create offers from created item ids.
- [x] Update docs without storing tokens.
