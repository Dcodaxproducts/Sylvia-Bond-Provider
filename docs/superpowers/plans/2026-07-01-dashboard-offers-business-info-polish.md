# Dashboard Offers Business Info Polish Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Tighten dashboard tab UI consistency, make Offers empty/create behavior production-ready, warn providers before Business Info updates that trigger re-approval, and reseed backend inventory/offers through real APIs.

**Architecture:** Dashboard owns shared tab chrome such as notification actions; feature tabs keep their own bodies and controllers. Offers create navigation stays in `features/offers`, while the floating action is owned by `OffersScreen` through `Scaffold.floatingActionButton`. Business Info form widgets own form primitives; `BusinessInfoScreen` orchestrates confirmation, save, session clear, and navigation through app controllers/services.

**Tech Stack:** Flutter, GetX, `ScreenUtil`, existing app widgets (`AppTabAppBar`, `PrimaryFAB`, `EmptyStateWidget`, `ConfirmationSheet`, `AppNav`), provider REST APIs at `https://gift.dcodax.net/`.

---

### Task 1: Plan Tracker

**Files:**
- Create: `.agent/plan/checklists/dashboard-offers-business-info-polish.md`

- [ ] **Step 1: Write tracker checklist**

Create a repo-local checklist that mirrors this plan:

```markdown
# Checklist: dashboard-offers-business-info-polish

> **Status:** 0/7 tasks done
> **Scope:** Dashboard tab spacing/header polish, Offers empty/FAB behavior, Business Info re-approval warning/logout, and real API reseeding.

---

### Task 1: Plan Tracker
- [ ] Create plan/checklist docs.

---

### Task 2: Red Tests
- [ ] Add failing tests for Home spacing, shared notification headers, Offers empty/FAB behavior, and Business Info confirmation/logout.

---

### Task 3: Shared Dashboard Notification Header
- [ ] Add shared notification button/header widgets.
- [ ] Apply to Home, Items, Orders, Offers, and Settings tab app bars.

---

### Task 4: Home Spacing
- [ ] Reduce Home metric-grid to performance-card vertical gap.

---

### Task 5: Offers Empty State And FAB
- [ ] Move create action to FAB when visible offers exist.
- [ ] Show empty state with create action when no offers are visible.

---

### Task 6: Business Info Approval Warning
- [ ] Confirm before PATCH.
- [ ] On successful update, clear local session and navigate to Login.

---

### Task 7: Backend Seed
- [ ] Login with QA provider.
- [ ] Create inventory items.
- [ ] Create offers from created item ids.
- [ ] Update docs without storing tokens.
```

- [ ] **Step 2: Verify tracker exists**

Run:

```bash
test -f .agent/plan/checklists/dashboard-offers-business-info-polish.md
```

Expected: exit `0`.

---

### Task 2: Red Tests

**Files:**
- Modify: `test/features/dashboard/dashboard_screen_test.dart`
- Modify: `test/features/items/items_screen_test.dart`
- Modify: `test/features/offers/offers_screen_test.dart`
- Modify: `test/features/business_info/business_info_screen_test.dart`

- [ ] **Step 1: Add failing Dashboard/Home assertions**

Add expectations that:
- Home metric grid to performance-card gap is `12.sp`.
- Dashboard tab headers expose notification buttons on Items, Offers, Orders, and Settings.

Run:

```bash
fvm flutter test test/features/dashboard/dashboard_screen_test.dart
```

Expected: FAIL because shared tab notification buttons and reduced gap are not implemented yet.

- [ ] **Step 2: Add failing Offers assertions**

Update the existing Offers screen test to expect:
- `create_offer_button` is absent when offers exist.
- `offers_create_fab` is present when offers exist.
- Empty offers show `offers_empty_state` and `create_offer_button`.

Run:

```bash
fvm flutter test test/features/offers/offers_screen_test.dart
```

Expected: FAIL because Offers still renders a top create button and has no empty branch.

- [ ] **Step 3: Add failing Business Info confirmation/logout assertions**

Update Business Info screen test to expect:
- Save first opens `business_info_update_confirmation`.
- PATCH happens only after confirming.
- Successful update calls auth local clear session and routes to `LoginScreen`.

Run:

```bash
fvm flutter test test/features/business_info/business_info_screen_test.dart
```

Expected: FAIL because current save patches immediately and stays on Business Info.

---

### Task 3: Shared Dashboard Notification Header

**Files:**
- Create: `lib/features/dashboard/presentation/widgets/header/dashboard_notification_button.dart`
- Create: `lib/features/dashboard/presentation/widgets/header/dashboard_tab_header.dart`
- Modify: `lib/features/home/presentation/widgets/header/home_header.dart`
- Modify: `lib/features/items/presentation/view/items_screen.dart`
- Modify: `lib/features/offers/presentation/view/offers_screen.dart`
- Modify: `lib/features/orders/presentation/widgets/orders_header.dart`
- Modify: `lib/features/settings/presentation/widgets/hub/settings_tab_header.dart`

- [ ] **Step 1: Implement shared notification button**

`DashboardNotificationButton` opens `NotificationsScreen` using `AppNav.push` and renders the existing 40sp outlined bell style with optional unread dot.

- [ ] **Step 2: Implement shared title header**

`DashboardTabHeader` renders title text plus `DashboardNotificationButton`. Use it for simple title tabs.

- [ ] **Step 3: Apply to destination headers**

Use the shared button in Home and Settings custom headers, and the shared title header in Items, Offers, and Orders. Keep no back button on tab destinations.

- [ ] **Step 4: Verify**

Run:

```bash
fvm flutter test test/features/dashboard/dashboard_screen_test.dart test/features/items/items_screen_test.dart test/features/offers/offers_screen_test.dart test/features/settings/settings_screen_test.dart test/features/orders/orders_screen_test.dart
```

Expected: PASS for header-related coverage after implementation.

---

### Task 4: Home Spacing

**Files:**
- Modify: `lib/features/home/presentation/view/home_screen.dart`

- [ ] **Step 1: Reduce grid-to-chart gap**

Change the `SizedBox` between `HomeMetricGrid` and `HomePerformanceCard` from `24.sp` to `12.sp`.

- [ ] **Step 2: Verify**

Run:

```bash
fvm flutter test test/features/dashboard/dashboard_screen_test.dart
```

Expected: PASS.

---

### Task 5: Offers Empty State And FAB

**Files:**
- Modify: `lib/features/offers/presentation/controller/offers_controller.dart`
- Modify: `lib/features/offers/presentation/view/offers_screen.dart`
- Modify: `lib/features/offers/presentation/widgets/list/offers_list_view.dart`
- Delete or leave unused only if no longer imported: `lib/features/offers/presentation/widgets/list/create_offer_button.dart`

- [ ] **Step 1: Add controller visibility getters**

Add `hasVisibleOffers` and use existing `filteredOffers` so filter-specific empty states work.

- [ ] **Step 2: Move create action to FAB**

In `OffersScreen`, render `PrimaryFAB` with key `offers_create_fab` only when `controller.hasVisibleOffers` and not initial-loading.

- [ ] **Step 3: Add empty state**

In `OffersListView`, if `!controller.hasVisibleOffers`, render `EmptyStateWidget` with key `offers_empty_state`, title `no_offers_found`, subtitle `no_offers_found_subtitle`, and action `create_new_offer`.

- [ ] **Step 4: Verify**

Run:

```bash
fvm flutter test test/features/offers/offers_screen_test.dart
```

Expected: PASS.

---

### Task 6: Business Info Approval Warning

**Files:**
- Modify: `lib/features/business_info/presentation/view/business_info_screen.dart`
- Modify: `lib/features/business_info/presentation/widgets/business/business_info_form.dart`
- Modify: `lib/features/auth/presentation/controller/auth_controller.dart`
- Modify: `assets/languages/en.json`
- Modify: `assets/languages/ar.json`

- [ ] **Step 1: Let form build a validated request**

Replace direct controller save from `BusinessInfoFormState.submit()` with `BusinessInfoRequestModel? buildValidatedRequest()`.

- [ ] **Step 2: Confirm in screen**

`BusinessInfoScreen` calls `buildValidatedRequest()`, shows `ConfirmationSheet.show<bool>`, and only patches after the user confirms.

- [ ] **Step 3: Clear session and route Login after successful PATCH**

Add `AuthController.clearSession()` that delegates to `authService.clearSession()` and clears `_session`. After successful business-info PATCH, call it and `AppNav.pushAndRemoveUntil(const LoginScreen())`.

- [ ] **Step 4: Add translations**

Add keys:
- `business_info_update_warning_title`
- `business_info_update_warning_subtitle`
- `business_info_update_warning_action`
- `business_info_updated_login_again`

- [ ] **Step 5: Verify**

Run:

```bash
fvm flutter test test/features/business_info/business_info_screen_test.dart test/features/settings/settings_screen_test.dart
```

Expected: PASS.

---

### Task 7: Backend Seed

**Files:**
- Modify: `docs/api/provider_test_account.md`

- [ ] **Step 1: Login**

Run a `curl` login with `shafiquecbl@gmail.com` and the QA password from the project owner, and store token only in shell memory.

- [ ] **Step 2: Create inventory items**

Use `POST /api/v1/provider/inventory` with gift category ids from lookup. Create at least two usable items.

- [ ] **Step 3: Create offers**

Use created item ids in `POST /api/v1/provider/offers`. Create at least one active/pending offer depending backend approval behavior.

- [ ] **Step 4: Verify list endpoints**

Run:

```bash
GET /api/v1/provider/inventory/lookup
GET /api/v1/provider/offers?limit=20
```

Expected: data length is greater than zero.

- [ ] **Step 5: Update docs**

Append created item/offer ids and timestamps to `docs/api/provider_test_account.md`. Do not write bearer tokens.

---

### Final Verification

Run:

```bash
fvm dart format --page-width 110 <changed dart files>
fvm flutter analyze
fvm flutter test test/features/dashboard/dashboard_screen_test.dart test/features/items/items_screen_test.dart test/features/offers/offers_screen_test.dart test/features/business_info/business_info_screen_test.dart test/features/settings/settings_screen_test.dart test/features/orders/orders_screen_test.dart
git diff --check
code-review-graph update --brief
```

Expected: analyze clean, tests pass, diff check clean, graph update completes.
