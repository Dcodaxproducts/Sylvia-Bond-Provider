# Orders P-06 Update Status + Notifications Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build both P-06 screens from `Gift shop/🚚 P-06_ Update Order Status.png`.

**Architecture:** Keep P-06 inside the existing `orders` feature. Extend Orders dummy models/service/controller, then add pushed route screens for Order Details and Notifications using `AppNav.push`.

**Tech Stack:** Flutter, GetX, `flutter_screenutil`, existing app design tokens/widgets.

---

### Task 1: Red Tests

**Files:**
- Modify: `test/features/orders/orders_screen_test.dart`

- [x] Add failing assertions for `OrderDetailsScreen`, `OrderNotificationsScreen`, and route navigation from Orders.
- [x] Run `fvm flutter test test/features/orders/orders_screen_test.dart`.
- [x] Confirm failure is caused by missing P-06 files/routes.

### Task 2: Data + Controller

**Files:**
- Create: `lib/features/orders/data/model/order_details_models.dart`
- Create: `lib/features/orders/data/model/order_notification_models.dart`
- Modify: `lib/features/orders/domain/service/orders_service.dart`
- Modify: `lib/features/orders/domain/service/orders_service_impl.dart`
- Modify: `lib/features/orders/presentation/controller/orders_controller.dart`

- [x] Add dummy detail and notification models.
- [x] Expose detail/notification data through service methods.
- [x] Add controller helpers for detail lookup and status updates.
- [x] Run `fvm flutter analyze`.

### Task 3: P-06 Screens + Widgets

**Files:**
- Create: `lib/features/orders/presentation/view/order_details_screen.dart`
- Create: `lib/features/orders/presentation/view/order_notifications_screen.dart`
- Create: `lib/features/orders/presentation/widgets/details/*.dart`
- Create: `lib/features/orders/presentation/widgets/notifications/*.dart`
- Modify: `lib/features/orders/presentation/widgets/assigned_order_card.dart`
- Modify: `lib/features/orders/presentation/widgets/orders_header.dart`

- [x] Build Order Details with summary, fulfillment dropdown, timeline, and item totals.
- [x] Build Notifications with grouped Today/Yesterday notification cards.
- [x] Wire Process/Details and notification icon through `AppNav.push`.
- [x] Run `fvm flutter test test/features/orders/orders_screen_test.dart`.

### Task 4: Docs + Verification

**Files:**
- Modify: `.agent/context/registry.md`
- Modify: `.agent/memory/decisions.md`
- Modify: `.agent/memory/learning_log.md`
- Modify: `docs/api/orders_api.md`

- [x] Update architecture notes and API stub.
- [x] Run `fvm flutter analyze`.
- [x] Run `fvm flutter test`.
- [x] Run `jq empty assets/languages/en.json assets/languages/ar.json`.
- [x] Run `git diff --check`.
