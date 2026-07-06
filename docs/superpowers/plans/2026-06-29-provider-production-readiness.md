# Provider Production Readiness Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Turn the current provider app from design/API prototype into production-ready, UI-wired feature slices with correct architecture ownership and no misleading dummy actions.

**Architecture:** Keep every product area inside its own `lib/features/<feature>/data`, `domain`, and `presentation` layers. `Settings` is a navigation hub only; feature APIs such as profile, business info, notifications, support, payouts, orders, reviews, chat, uploads, and refunds live in their own feature folders. Flow stays `Controller -> Service -> Repository -> ApiClient`; repositories accept primitive query/body data and return `ApiResult<Response>`, services parse models and own use cases, controllers own UI state, and widgets own form primitives.

**Tech Stack:** Flutter, GetX, `ApiClient`/`ApiResult`, `AppNav`, existing design system widgets, `skeletonizer`, FVM Flutter 3.41.9.

---

## Source Audits

- `docs/api/full_provider_feature_api_ui_audit.md`
- `docs/api/navigation_api_gap_audit.md`
- `docs/api/provider_design_gap_audit.md`
- `docs/api/payouts_api.md`
- `.agent/skills/flutter/architecture.md`

## Global Implementation Rules

- Do not add more API methods to `features/settings` except hub-only static data needed to render the settings list.
- Do not inject `ApiClient`, `SharedPreferences`, `SharedKeys`, or persistence helpers into services, controllers, widgets, or mixins.
- Do not make repositories accept request models or return response models. Repositories send strings/maps to `ApiClient` and return `ApiResult<Response>`.
- Do not pass GetX controllers as widget parameters. Widgets that need feature state use `GetBuilder<FeatureController>` internally.
- Keep `TextEditingController`, `FocusNode`, and `GlobalKey<FormState>` in widget state, not GetX controllers.
- Use `PrimaryButton`, `PrimaryFAB`, `CustomTextField`, `AppRouteHeader`, `AppStateWidgets`, and `skeletonizer` wrappers before creating local UI primitives.
- A visible action is production-ready only when it calls the intended controller/service path, has loading/error/success behavior, and has tests covering the UI path.
- No API-backed screen should show dummy business data during initial load. Initial load uses skeletons. API failure uses empty/error/retry unless design fallback is explicitly approved.
- Bottom nav belongs only to `DashboardScreen`; tab bodies do not show back buttons, and pushed routes do not render fake bottom nav.

## Feature Ownership Map

| Feature | Owns | Must not own |
| --- | --- | --- |
| `settings` | Settings hub sections, local route decisions, logout row composition | Profile API, notification preferences/list API, business-info API, support/contact API |
| `profile` | `GET/PATCH /auth/me`, edit-profile screen, avatar URL display | Password/session/delete-account flows |
| `business_info` | `GET/PATCH /provider/business-info`, business hours, fulfillment methods, store address, category selection | Static settings hub rows |
| `notifications` | `/notifications`, summary, preferences, read/read-all/action, Home/Orders bell routes | Order dummy notification data inside `orders` |
| `support` | Help center/contact UX and support-chat handoff | Silent local-only success toasts |
| `uploads` | Upload folder flows for avatars, item media, chat/support attachments | Feature-specific business save logic |
| `payouts` | Payout summary/history/preview/request/methods/earnings | Settings-owned payout state |
| `orders` | Assigned orders, status actions, reject reasons, detail, timeline, checklist | Notification list storage |
| `refunds` | `/provider/refund-requests` list/detail/action | Hidden order-detail placeholder actions |
| `items` | Inventory list/stats/lookup/create/detail/update/delete and item media/category payload | Offer item selection UI |
| `offers` | Offer list/create/detail/update/delete and inventory item picker | Static selected item/date widgets |
| `ratings` | Reviews summary/list/filter/options/response actions | Chat threads/messages |
| `chat` | `/chats` threads/messages/read/status/quick-replies | Local-only review chat state |
| `history` | History/performance/revenue/ratings analytics/recent/export | Editable ratings settings |

## Recommended Execution Order

1. Architecture boundary cleanup: split Settings-owned feature APIs into proper feature folders.
2. Edit Profile: small, independent, visible route fix for the wrong Settings navigation.
3. Notifications: move notification preferences out of Settings and add list routes for Home/Orders bells.
4. Payouts: complete missing production actions because existing API layer is closest to UI-ready.
5. Orders: expand actions/reject/status/checklist/timeline and replace dummy notifications.
6. Items and Offers: wire create flows after category/media/item/date decisions are represented in UI.
7. Business Info: rebuild the full provider profile form.
8. Reviews and Chat: split review responses from real chat APIs.
9. History and Refunds: complete filters/export and add refund request screens.
10. Production cleanup: no-op controls, dummy fallback, missing empty/error states, design parity fixes.

---

### Task 1: Architecture Guardrails And Settings Boundary Cleanup

**Files:**
- Create: `test/features/settings/settings_architecture_test.dart`
- Create: `lib/features/profile/data/model/profile_model.dart`
- Create: `lib/features/profile/data/model/profile_request_model.dart`
- Create: `lib/features/profile/data/model/models.dart`
- Create: `lib/features/profile/data/repository/profile_repo.dart`
- Create: `lib/features/profile/data/repository/profile_repo_impl.dart`
- Create: `lib/features/profile/domain/service/profile_service.dart`
- Create: `lib/features/profile/domain/service/profile_service_impl.dart`
- Create: `lib/features/profile/domain/binding/profile_binding.dart`
- Create: `lib/features/profile/presentation/controller/profile_controller.dart`
- Create: `lib/features/business_info/data/model/*`
- Create: `lib/features/business_info/data/repository/business_info_repo.dart`
- Create: `lib/features/business_info/data/repository/business_info_repo_impl.dart`
- Create: `lib/features/business_info/domain/service/business_info_service.dart`
- Create: `lib/features/business_info/domain/service/business_info_service_impl.dart`
- Create: `lib/features/business_info/domain/binding/business_info_binding.dart`
- Create: `lib/features/business_info/presentation/controller/business_info_controller.dart`
- Create: `lib/features/notifications/data/model/*`
- Create: `lib/features/notifications/data/repository/notifications_repo.dart`
- Create: `lib/features/notifications/data/repository/notifications_repo_impl.dart`
- Create: `lib/features/notifications/domain/service/notifications_service.dart`
- Create: `lib/features/notifications/domain/service/notifications_service_impl.dart`
- Create: `lib/features/notifications/domain/binding/notifications_binding.dart`
- Create: `lib/features/notifications/presentation/controller/notifications_controller.dart`
- Modify: `lib/features/settings/data/model/models.dart`
- Modify: `lib/features/settings/data/repository/settings_repo.dart`
- Modify: `lib/features/settings/data/repository/settings_repo_impl.dart`
- Modify: `lib/features/settings/domain/service/settings_service.dart`
- Modify: `lib/features/settings/domain/service/settings_service_impl.dart`
- Modify: `lib/features/settings/presentation/controller/settings_controller.dart`
- Modify: `lib/features/settings/domain/binding/settings_binding.dart`
- Modify: `lib/core/helper/get_di.dart`

- [ ] **Step 1: Write architecture tests before moving files**

  Add tests that scan `lib/features/settings` source text and fail if Settings owns feature APIs:

  ```dart
  test('settings stays a navigation hub and does not own feature APIs', () {
    final files = Directory('lib/features/settings').listSync(recursive: true).whereType<File>();
    final source = files.map((file) => file.readAsStringSync()).join('\n');

    expect(source, isNot(contains('providerBusinessInfo')));
    expect(source, isNot(contains('notificationPreferences')));
    expect(source, isNot(contains('authMe')));
    expect(source, isNot(contains('NotificationSettingModel')));
    expect(source, isNot(contains('BusinessInfoModel')));
    expect(source, isNot(contains('ProfileModel')));
  });
  ```

- [ ] **Step 2: Run guardrail test and confirm it fails**

  Run: `fvm flutter test test/features/settings/settings_architecture_test.dart`

  Expected: FAIL because Settings currently contains profile, business info, and notification preference data/API code.

- [ ] **Step 3: Move models and API ownership into feature folders**

  Move profile files to `features/profile`, business files to `features/business_info`, and notification files to `features/notifications`. Keep `settings/data/model/item_model.dart`, `section_model.dart`, `support_option_model.dart`, `privacy_info_model.dart`, and `settings_data.dart` only if they are hub/static display models.

- [ ] **Step 4: Rebuild bindings in `get_di.dart`**

  Add `ProfileBinding()`, `BusinessInfoBinding()`, and `NotificationsBinding()` before `SettingsBinding()`. `SettingsBinding` should register only Settings hub repo/service/controller.

- [ ] **Step 5: Run architecture tests**

  Run:

  ```bash
  fvm flutter test test/features/settings/settings_architecture_test.dart
  fvm flutter analyze
  ```

  Expected: PASS with no Settings-owned feature API references and no analyzer errors.

---

### Task 2: Edit Profile Route And `PATCH /auth/me`

**Files:**
- Create: `lib/features/profile/presentation/view/edit_profile_screen.dart`
- Create: `lib/features/profile/presentation/widgets/edit_profile_form.dart`
- Create: `lib/features/profile/presentation/widgets/profile_avatar_picker.dart`
- Create: `test/features/profile/profile_api_integration_test.dart`
- Create: `test/features/profile/edit_profile_screen_test.dart`
- Modify: `lib/features/settings/presentation/view/settings_screen.dart`
- Modify: `lib/features/settings/presentation/widgets/hub/settings_profile_header.dart`

- [x] **Step 1: Add API tests**

  Cover `ProfileService.getProfile()` parsing `GET /auth/me` and `ProfileService.updateProfile()` serializing:

  ```json
  {
    "firstName": "Shafique",
    "lastName": "Provider",
    "phone": "+15551234567",
    "avatarUrl": "https://cdn.example.com/provider-avatars/avatar.png"
  }
  ```

- [x] **Step 2: Build the screen with widget-owned form primitives**

  `EditProfileScreen` uses `AppRouteHeader`, `CustomTextField`, `PrimaryButton`, skeleton on initial `ProfileController.loadProfile()`, and a fixed avatar picker. Avatar upload is now wired through `ProfileAvatarSourceSheet`, screen-owned `ImagePicker`, shared `UploadsController`, and `ProfileController.updateProfile(avatarUrl: ...)`.

- [x] **Step 3: Correct Settings navigation**

  `profile` row pushes `EditProfileScreen`. Notification preferences row pushes the notification preferences screen from `features/notifications`.

- [x] **Step 4: Verify visible route behavior**

  Run:

  ```bash
  fvm flutter test test/features/profile/profile_api_integration_test.dart
  fvm flutter test test/features/profile/edit_profile_screen_test.dart
  fvm flutter test test/features/settings/settings_screen_test.dart
  fvm flutter analyze
  ```

---

### Task 3: Notifications Feature

**Files:**
- Create: `lib/features/notifications/data/enum/notification_filter.dart`
- Create: `lib/features/notifications/data/enum/notification_type.dart`
- Create: `lib/features/notifications/data/model/notification_model.dart`
- Create: `lib/features/notifications/data/model/notification_summary_model.dart`
- Create: `lib/features/notifications/data/model/notification_preferences_request_model.dart`
- Create: `lib/features/notifications/presentation/view/notification_preferences_screen.dart`
- Create: `lib/features/notifications/presentation/view/notifications_screen.dart`
- Create: `test/features/notifications/notifications_api_integration_test.dart`
- Create: `test/features/notifications/notifications_screen_test.dart`
- Modify: `lib/features/home/presentation/widgets/home_header.dart`
- Modify: `lib/features/orders/presentation/view/order_notifications_screen.dart`

- [x] **Step 1: Move current preference UI out of Settings**

  Rename `UserSettingsScreen` conceptually to notification preferences. Keep labels aligned with the current design, but the route belongs to `features/notifications`.

- [x] **Step 2: Add notification list APIs**

  Repo methods: list, summary, mark one read, mark all read, action. Service parses envelopes into notification models. Controller owns filter, type, unread count, pagination/loading/error state.

- [x] **Step 3: Wire route entry points**

  Home bell opens `NotificationsScreen()`. Orders bell opens `NotificationsScreen(initialType: NotificationType.order)`. Remove local dummy notification data from Orders after the shared list is live.

- [x] **Step 4: Verify**

  Run:

  ```bash
  fvm flutter test test/features/notifications/notifications_api_integration_test.dart
  fvm flutter test test/features/notifications/notifications_screen_test.dart
  fvm flutter test test/features/home/home_api_integration_test.dart
  fvm flutter test test/features/orders/orders_screen_test.dart
  fvm flutter analyze
  ```

---

### Task 4: Payouts Production Actions

**Files:**
- Create: `lib/features/payouts/data/model/earnings_summary_model.dart`
- Create: `lib/features/payouts/data/model/earnings_chart_model.dart`
- Create: `lib/features/payouts/data/model/earnings_ledger_model.dart`
- Create: `lib/features/payouts/data/model/method_update_request_model.dart`
- Create: `lib/features/payouts/data/model/method_verification_request_model.dart`
- Create: `lib/features/payouts/presentation/view/payout_method_detail_screen.dart`
- Create: `lib/features/payouts/presentation/widgets/methods/payout_method_actions_sheet.dart`
- Create: `lib/features/payouts/presentation/widgets/forms/payout_preview_panel.dart`
- Modify: `lib/features/payouts/data/repository/payouts_repo.dart`
- Modify: `lib/features/payouts/domain/service/payouts_service_impl.dart`
- Modify: `lib/features/payouts/presentation/controller/payouts_controller.dart`
- Modify: `lib/features/payouts/presentation/view/earnings_screen.dart`
- Modify: `lib/features/payouts/presentation/view/request_payout_screen.dart`
- Modify: `lib/features/payouts/presentation/view/payout_methods_screen.dart`
- Modify: `lib/features/payouts/presentation/widgets/forms/payout_result_card.dart`
- Modify: `test/features/payouts/payouts_api_integration_test.dart`
- Modify: `test/features/payouts/payouts_screen_test.dart`

- [x] **Step 1: Parallelize initial payout load**

  Replace sequential summary/history/method calls with parallel orchestration in the service. Preserve partial success: a failed methods call must not discard successful summary/history data.

- [x] **Step 2: Wire request preview**

  `RequestPayoutScreen` debounces amount/method changes and calls `GET /provider/payouts/preview?amount=&payoutMethodId=`. Render backend amount, fee, and net receive values with loading/error states.

- [x] **Step 3: Add method detail/actions**

  Tapping a method opens detail/actions. Supported actions: set default, verify, delete/deactivate, metadata-only edit for `accountHolderName`, `bankName`, and `isActive`. Do not allow routing/account/account-type/country/currency editing.

- [x] **Step 4: Add earnings endpoints**

  Use `/provider/earnings/summary`, `/chart`, and `/ledger`. Stop deriving earnings chart from payout history once backend chart data loads.

- [x] **Step 5: Fix result navigation**

  `view_payout_history` routes to `PayoutHistoryScreen` or created payout detail instead of only popping.

- [x] **Step 6: Verify**

  Run:

  ```bash
  fvm flutter test test/features/payouts/payouts_api_integration_test.dart
  fvm flutter test test/features/payouts/payouts_screen_test.dart
  fvm flutter analyze
  ```

---

### Task 5: Orders Actions, Checklist, Timeline, And Notification Replacement

**Files:**
- Modify: `lib/features/orders/data/enum/assigned_order_status.dart`
- Modify: `lib/features/orders/data/model/order_action_request_model.dart`
- Modify: `lib/features/orders/presentation/controller/orders_controller.dart`
- Modify: `lib/features/orders/presentation/view/orders_screen.dart`
- Modify: `lib/features/orders/presentation/view/order_details_screen.dart`
- Create: `lib/features/orders/presentation/widgets/actions/order_action_sheet.dart`
- Create: `lib/features/orders/presentation/widgets/actions/order_reject_reason_sheet.dart`
- Create: `lib/features/orders/presentation/widgets/details/order_checklist_card.dart`
- Modify: `test/features/orders/orders_api_integration_test.dart`
- Modify: `test/features/orders/orders_screen_test.dart`

- [x] **Step 1: Expand status metadata**

  Cover `ALL`, `PENDING`, `ACCEPTED`, `PROCESSING`, `PACKED`, `READY_TO_FULFILL`, `SHIPPED`, `OUT_FOR_DELIVERY`, `DELIVERED`, `COMPLETED`, `CANCELLED`, `REJECTED`, `REFUND_REQUESTED`, `REFUND_PROCESSING`, `REFUNDED`, and `REFUND_REJECTED`. Keep stable enum metadata as constructor fields.

- [x] **Step 2: Add action sheet**

  Detail more/process buttons open allowed actions: accept, reject, update status, fulfill. Reject opens reject-reason sheet using `GET /provider/orders/reject-reasons`. Shipping statuses collect carrier, tracking number, estimated delivery, dispatch date, and notify customer when required.

- [x] **Step 3: Surface checklist and timeline**

  Detail screen shows timeline and checklist sections with loading/error/update states. Checklist toggles call `PATCH /provider/orders/{id}/checklist`.

- [x] **Step 4: Decide barcode FAB behavior**

  If no backend scanner endpoint exists, replace the no-op FAB with manual order search or remove it from the tab until product approves scanner behavior.

- [x] **Step 5: Replace dummy order notifications**

  Route order notification entry points to `features/notifications` filtered by `ORDER`.

- [x] **Step 6: Verify**

  Run:

  ```bash
  fvm flutter test test/features/orders/orders_api_integration_test.dart
  fvm flutter test test/features/orders/orders_screen_test.dart
  fvm flutter analyze
  ```

---

### Task 6: Uploads Infrastructure

**Progress:** Core upload feature and profile avatar upload are implemented. Reusable item/chat/support picker UI remains pending.

**Files:**
- Create: `lib/features/uploads/data/enum/upload_folder.dart`
- Create: `lib/features/uploads/data/enum/upload_picker_item_status.dart`
- Create: `lib/features/uploads/data/model/upload_file_model.dart`
- Create: `lib/features/uploads/data/model/upload_picker_item_model.dart`
- Create: `lib/features/uploads/data/model/presigned_upload_model.dart`
- Create: `lib/features/uploads/data/model/upload_result_model.dart`
- Create: `lib/features/uploads/data/repository/uploads_repo.dart`
- Create: `lib/features/uploads/data/repository/uploads_repo_impl.dart`
- Create: `lib/features/uploads/domain/service/uploads_service.dart`
- Create: `lib/features/uploads/domain/service/uploads_service_impl.dart`
- Create: `lib/features/uploads/domain/binding/uploads_binding.dart`
- Create: `lib/features/uploads/presentation/controller/uploads_controller.dart`
- Create: `lib/features/uploads/presentation/widgets/upload_picker.dart`
- Create: `test/features/uploads/uploads_api_integration_test.dart`
- Modify: `lib/core/helper/get_di.dart`

- [x] **Step 1: Build folders enum**

  Include `provider-avatars`, `provider-logos`, `provider-covers`, `provider-documents`, `provider-item-images`, `chat-attachments`, `provider-support-attachments`, and `support-chat-attachments`.

- [x] **Step 2: Build a reusable upload picker**

  The widget exposes selected-file previews, remove button, max-count rules, upload progress, error state, and final URLs. Feature screens consume URLs; upload feature owns upload state.

- [x] **Step 3: Verify**

  Run:

  ```bash
  fvm flutter test test/features/uploads/uploads_api_integration_test.dart
  fvm flutter analyze
  ```

---

### Task 7: Items Create/Edit Production Flow

**Files:**
- Create: `lib/features/items/data/model/create_item_request_model.dart`
- Create: `lib/features/items/data/model/update_item_request_model.dart`
- Create: `lib/features/items/presentation/view/edit_item_screen.dart`
- Create: `lib/features/items/presentation/widgets/forms/item_category_picker.dart`
- Modify: `lib/features/items/data/repository/items_repo.dart`
- Modify: `lib/features/items/domain/service/items_service_impl.dart`
- Modify: `lib/features/items/presentation/controller/items_controller.dart`
- Modify: `lib/features/items/presentation/view/add_item_screen.dart`
- Modify: `lib/features/items/presentation/widgets/forms/item_media_upload.dart`
- Modify: `test/features/items/items_api_integration_test.dart`
- Modify: `test/features/items/items_screen_test.dart`

- [ ] **Step 1: Resolve category source in code**

  Use the existing `giftCategoriesLookup` endpoint if backend confirms item categories come from gift categories; otherwise use provider-business-categories only if product accepts that mapping. The UI must store a real `categoryId`, not a label.

- [ ] **Step 2: Wire `POST /provider/inventory`**

  Required payload: `name`, `price`, `categoryId`. Optional payload: `description`, `shortDescription`, `currency`, `imageUrls`, `variants`. Remove or remap `stockLimit` because Swagger does not expose a simple stock field.

- [ ] **Step 3: Replace dummy media**

  Use `uploads` picker for `provider-item-images`; serialize uploaded URLs into create/update requests.

- [ ] **Step 4: Add edit/detail path**

  Use `GET/PATCH/DELETE /provider/inventory/{id}` with loading/error/success states and no local-only pop on submit.

- [ ] **Step 5: Verify**

  Run:

  ```bash
  fvm flutter test test/features/items/items_api_integration_test.dart
  fvm flutter test test/features/items/items_screen_test.dart
  fvm flutter analyze
  ```

---

### Task 8: Offers Create/Edit Production Flow

**Files:**
- Create: `lib/features/offers/data/model/create_offer_request_model.dart`
- Create: `lib/features/offers/data/model/update_offer_request_model.dart`
- Create: `lib/features/offers/presentation/view/offer_detail_screen.dart`
- Create: `lib/features/offers/presentation/widgets/forms/offer_item_picker.dart`
- Create: `lib/features/offers/presentation/widgets/forms/offer_date_picker_fields.dart`
- Modify: `lib/features/offers/presentation/view/create_offer_screen.dart`
- Modify: `lib/features/offers/presentation/controller/offers_controller.dart`
- Modify: `test/features/offers/offers_api_integration_test.dart`
- Modify: `test/features/offers/offers_screen_test.dart`

- [ ] **Step 1: Replace static item card**

  Use `GET /provider/inventory/lookup` with search, empty, error, and selected states. Store selected `itemId`.

- [ ] **Step 2: Add missing payload fields**

  Add title field and date/time pickers. Required payload: `itemId`, `title`, `discountType`, `discountValue`, `startDate`. Optional payload: `description`, `endDate`, `eligibilityRules`, `isActive`.

- [ ] **Step 3: Add existing-offer actions**

  Offer detail supports edit/delete/status controls through `GET/PATCH/DELETE /provider/offers/{id}`.

- [ ] **Step 4: Verify**

  Run:

  ```bash
  fvm flutter test test/features/offers/offers_api_integration_test.dart
  fvm flutter test test/features/offers/offers_screen_test.dart
  fvm flutter analyze
  ```

---

### Task 9: Business Info / Provider Profile

**Files:**
- Create: `lib/features/business_info/presentation/view/business_info_screen.dart`
- Create: `lib/features/business_info/presentation/widgets/business_hours_editor.dart`
- Create: `lib/features/business_info/presentation/widgets/fulfillment_methods_selector.dart`
- Create: `lib/features/business_info/presentation/widgets/store_address_form.dart`
- Create: `test/features/business_info/business_info_api_integration_test.dart`
- Create: `test/features/business_info/business_info_screen_test.dart`
- Modify: `lib/features/settings/presentation/view/settings_screen.dart`

- [ ] **Step 1: Build full form fields**

  Include business name, legal name, tax ID, business category, email, phone, business address, service area, headquarters, website, store address, business hours, fulfillment methods, and auto-accept orders.

- [ ] **Step 2: Wire category and fulfillment controls**

  Category uses `CategoryController`; fulfillment serializes `PICKUP`, `DELIVERY`, or both. Business hours serialize into backend `businessHours`.

- [ ] **Step 3: Save through `PATCH /provider/business-info`**

  Do not send response-only approval/status/verification fields. Form values must update the request model, not reuse stale controller state.

- [ ] **Step 4: Verify**

  Run:

  ```bash
  fvm flutter test test/features/business_info/business_info_api_integration_test.dart
  fvm flutter test test/features/business_info/business_info_screen_test.dart
  fvm flutter analyze
  ```

---

### Task 10: Reviews And Chat Split

**Files:**
- Modify: `lib/features/ratings/data/model/*`
- Modify: `lib/features/ratings/presentation/view/customer_reviews_screen.dart`
- Modify: `lib/features/ratings/presentation/view/review_response_screen.dart`
- Create: `lib/features/ratings/presentation/widgets/reviews/review_filter_sheet.dart`
- Create: `lib/features/chat/data/model/*`
- Create: `lib/features/chat/data/repository/chat_repo.dart`
- Create: `lib/features/chat/data/repository/chat_repo_impl.dart`
- Create: `lib/features/chat/domain/service/chat_service.dart`
- Create: `lib/features/chat/domain/service/chat_service_impl.dart`
- Create: `lib/features/chat/domain/binding/chat_binding.dart`
- Create: `lib/features/chat/presentation/controller/chat_controller.dart`
- Create: `lib/features/chat/presentation/view/customer_chat_screen.dart`
- Modify: `test/features/ratings/ratings_api_integration_test.dart`
- Modify: `test/features/ratings/ratings_chat_screen_test.dart`

- [ ] **Step 1: Fix review response UI**

  Replace wrong `load_more_reviews` submit label with response wording. Submit/update/delete calls review response APIs and shows loading/error/success.

- [ ] **Step 2: Add review filters and pagination**

  Use `/provider/reviews/filter-options`; load more calls paginated reviews instead of no-op.

- [ ] **Step 3: Move chat into `features/chat`**

  Use `/api/v1/chats` thread/messages/read/status/quick-replies. Hide add/gallery/mic controls until upload attachments are integrated.

- [ ] **Step 4: Verify**

  Run:

  ```bash
  fvm flutter test test/features/ratings/ratings_api_integration_test.dart
  fvm flutter test test/features/ratings/ratings_chat_screen_test.dart
  fvm flutter analyze
  ```

---

### Task 10A: Settings Ratings And Chat Navigation Split

**Research Findings (2026-07-01):**
- Settings currently has one Support tile: `id='ratings_chat'`, `titleKey='provider_ratings_chat'`, routed to `CustomerReviewsScreen`.
- Reviews and chat are now separate feature/API slices:
  - Ratings/reviews: `/api/v1/provider/reviews...`
  - Chat: `/api/v1/chats...`
- A combined "Ratings & Chat" tile is now misleading after the feature split. Settings should expose two explicit destinations.

**Files:**
- Modify: `lib/features/settings/data/model/settings_data.dart`
- Modify: `lib/features/settings/presentation/view/settings_screen.dart`
- Modify: `assets/languages/en.json`
- Modify: `assets/languages/ar.json`
- Create: `lib/features/chat/presentation/view/chat_threads_screen.dart`
- Create: `lib/features/chat/presentation/widgets/chat_thread_tile.dart`
- Modify: `test/features/settings/settings_screen_test.dart`
- Modify: `test/features/ratings/ratings_chat_screen_test.dart`

- [x] **Step 1: Rename current Settings tile to Ratings**

  Change the existing support item from combined ratings/chat wording to ratings-only:

  ```dart
  ItemModel(
    id: 'ratings',
    titleKey: 'provider_ratings',
    subtitleKey: 'provider_ratings_subtitle',
    icon: Iconsax.star,
  )
  ```

  Route `ratings` to:

  ```dart
  AppNav.push(const CustomerReviewsScreen());
  ```

- [x] **Step 2: Add a separate Chat tile**

  Add a second support item:

  ```dart
  ItemModel(
    id: 'chat',
    titleKey: 'provider_chat',
    subtitleKey: 'provider_chat_subtitle',
    icon: Iconsax.message,
  )
  ```

  Route `chat` to a chat entry route in `features/chat`. If no thread-list route exists yet, add `ChatThreadsScreen` using `GET /api/v1/chats` and an empty state; do not open a hardcoded `CustomerChatScreen(threadId: 'chat_john')` in production UI.

- [x] **Step 3: Verify**

  Run:

  ```bash
  fvm flutter test test/features/settings/settings_screen_test.dart
  fvm flutter test test/features/ratings/ratings_chat_screen_test.dart
  fvm flutter analyze
  ```

---

### Task 11: Order History, Performance Analytics, And Refunds

**Research Findings (2026-07-01):**
- Current `history` feature mixes three product concepts:
  - Order History route: order list/export/status filters.
  - Performance Analytics route: revenue/completion charts.
  - Ratings analytics/recent order widgets inside Performance Analytics.
- Swagger exposes separate provider endpoints:
  - Order history/export: `GET /api/v1/provider/orders/history`, `GET /api/v1/provider/orders/export`
  - Performance: `GET /api/v1/provider/orders/performance`
  - Revenue analytics: `GET /api/v1/provider/orders/analytics/revenue`
  - Ratings analytics: `GET /api/v1/provider/orders/analytics/ratings`
  - Recent orders: `GET /api/v1/provider/orders/recent`
  - Refunds: `/api/v1/provider/refund-requests...`
- `PerformanceAnalyticsScreen` currently has suspicious UI for production:
  - No-op calendar action.
  - No-op `filter` text button.
  - Status tabs and Recent Orders inside a performance screen.
  - Ratings summary inside performance, which may belong to Ratings unless product explicitly wants ratings analytics here.
  - A visible `save_changes` label/button in tests, despite analytics being read-only.

**Files:**
- Modify: `lib/features/settings/data/model/settings_data.dart`
- Modify: `lib/features/settings/presentation/view/settings_screen.dart`
- Modify: `lib/features/history/presentation/view/performance_analytics_screen.dart`
- Modify: `lib/features/history/presentation/view/order_history_performance_screen.dart`
- Create: `lib/features/history/presentation/widgets/history_filter_sheet.dart`
- Create: `lib/features/history/presentation/widgets/date_range_sheet.dart`
- Consider/create after research decision: `lib/features/performance/...` if performance ownership should split out of `history`.
- Create: `lib/features/refunds/data/enum/refund_status.dart`
- Create: `lib/features/refunds/data/model/*`
- Create: `lib/features/refunds/data/repository/refunds_repo.dart`
- Create: `lib/features/refunds/data/repository/refunds_repo_impl.dart`
- Create: `lib/features/refunds/domain/service/refunds_service.dart`
- Create: `lib/features/refunds/domain/service/refunds_service_impl.dart`
- Create: `lib/features/refunds/domain/binding/refunds_binding.dart`
- Create: `lib/features/refunds/presentation/controller/refunds_controller.dart`
- Create: `lib/features/refunds/presentation/view/refund_requests_screen.dart`
- Create: `lib/features/refunds/presentation/view/refund_request_detail_screen.dart`
- Modify: `test/features/history/history_api_integration_test.dart`
- Modify: `test/features/history/history_screen_test.dart`
- Create: `test/features/refunds/refunds_api_integration_test.dart`

- [x] **Step 1: Separate Order History from Performance Analytics responsibilities**

  Audit the current `history` feature and decide the final boundary before coding:

  - `OrderHistoryPerformanceScreen` should be order-history focused: completion summary, history list, export, status/date filters.
  - `PerformanceAnalyticsScreen` should be performance focused: performance KPI and revenue chart from performance/revenue endpoints.
  - Move Recent Orders/status tabs out of `PerformanceAnalyticsScreen` unless design/product confirms this screen should include an order-list section.
  - Move Ratings Summary out of `PerformanceAnalyticsScreen` unless product confirms `GET /provider/orders/analytics/ratings` belongs here instead of Ratings.
  - Remove read-only `save_changes` from analytics.

- [x] **Step 2: Parallelize history/performance reads**

  History, recent, performance, revenue, and ratings analytics are independent reads. Load in parallel and keep partial success.

- [x] **Step 3: Wire filters**

  Calendar/range buttons drive `range`, `fromDate`, and `toDate`. Order History filter sheet drives status/search/sort. Performance Analytics range sheet drives performance/revenue `range`; do not reuse order status tabs on performance-only analytics unless the backend query supports that concept.

- [x] **Step 4: Add refund requests feature**

  Implement list/summary/detail/action/reject-reasons for `/provider/refund-requests`. Action enum: `APPROVE`, `REJECT`; reject reasons: `ITEM_DELIVERED_AS_DESCRIBED`, `NO_DAMAGE_EVIDENCE`, `REFUND_WINDOW_EXPIRED`, `NOT_COVERED_BY_POLICY`, `OTHER`.

- [x] **Step 5: Verify**

  Run:

  ```bash
  fvm flutter test test/features/history/history_api_integration_test.dart
  fvm flutter test test/features/history/history_screen_test.dart
  fvm flutter test test/features/refunds/refunds_api_integration_test.dart
  fvm flutter analyze
  ```

---

### Task 12: Support / Help Center Decision

**Files:**
- Create: `lib/features/support/data/model/support_option_model.dart`
- Create: `lib/features/support/domain/binding/support_binding.dart`
- Create: `lib/features/support/presentation/view/help_center_screen.dart`
- Create: `lib/features/support/presentation/view/contact_support_screen.dart`
- Modify: `lib/features/settings/presentation/view/settings_screen.dart`
- Modify: `lib/features/settings/presentation/view/contact_us_screen.dart`

- [ ] **Step 1: Choose a non-dummy support behavior**

  Current Swagger has no direct support-ticket endpoint. Implement one approved behavior: static help content, external email/call launch, or support chat using `SUPPORT_CHAT`.

- [ ] **Step 2: Remove silent local-only submit**

  Contact form cannot show success without sending anything. If no endpoint is approved, the submit button opens external email with prefilled subject/body or is removed.

- [ ] **Step 3: Verify**

  Run:

  ```bash
  fvm flutter test test/features/settings/settings_screen_test.dart
  fvm flutter analyze
  ```

---

### Task 13: Production Cleanup And Regression Sweep

**Files:**
- Modify: all files touched by Tasks 1-12
- Update: `docs/api/full_provider_feature_api_ui_audit.md`
- Update: `docs/api/provider_design_gap_audit.md`
- Update: `.agent/plan/checklists/provider-production-readiness.md`
- Add handoff: `.agent/memory/handoffs/YYYY-MM-DD-provider-production-readiness-<slice>.md`

- [ ] **Step 1: Scan for no-op handlers**

  Run `rg "onTap: \\(\\) \\{\\}|onPressed: \\(\\) \\{\\}|AppNav.back\\(\\);"` and inspect every hit. Keep only intentional local UI controls and document why.

- [ ] **Step 2: Scan for dummy fallback on initial load**

  Run `rg "dummy|fallback|hasLoaded|isInitialLoading" lib/features`. Any API-backed initial load must show skeleton before data/failure.

- [ ] **Step 3: Run full verification**

  Run:

  ```bash
  fvm flutter test
  fvm flutter analyze
  ```

- [ ] **Step 4: Update reporting docs**

  Move completed APIs from "API layer exists" to "UI wired" only after the real visible UI path is covered by tests.

## Self-Review

- Spec coverage: This plan covers architecture ownership, Settings navigation, Edit Profile, Notifications, Payouts, Orders, Uploads, Items, Offers, Business Info, Ratings/Chat, History/Refunds, Support, dummy/no-op cleanup, and verification.
- Placeholder scan: No task uses vague future-work wording; every task has exact feature ownership, files, API paths, and verification commands.
- Type consistency: Repository/service/controller responsibilities follow `.agent/skills/flutter/architecture.md`; enums own static metadata through constructor fields, and backend parsing stays in response models/services.
