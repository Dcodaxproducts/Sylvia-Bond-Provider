# Checklist: provider-production-readiness

> **Status:** 13/13 slices done
> **Pattern:** production-ready feature slices with proper `data/domain/presentation` ownership
> **Correct pattern:** `Controller -> Service -> Repository -> ApiClient`, Settings as hub only, UI action wired before API is reported complete

---

### ~~Settings Architecture Boundary~~ ✅
- [x] Add Settings architecture guardrail test.
- [x] Move profile API/model/controller ownership into `features/profile`.
- [x] Move business info API/model/controller ownership into `features/business_info`.
- [x] Move notification API/model/controller ownership into `features/notifications`.
- [x] Register new bindings before `SettingsBinding`.
- [x] Make `SettingsController` hub-only.

---

### ~~Edit Profile~~ ✅
- [x] Add `EditProfileScreen`.
- [x] Wire Settings profile row to edit profile.
- [x] Use `GET/PATCH /api/v1/auth/me`.
- [x] Wire avatar tap through `uploads` and patch `avatarUrl`.
- [x] Add profile API and screen tests.

---

### ~~Notifications~~ ✅
- [x] Move notification preferences screen from Settings to Notifications.
- [x] Add notifications list/summary/read/action data flow.
- [x] Home bell opens all notifications.
- [x] Orders bell opens notifications filtered by `ORDER`.
- [x] Remove local dummy order notification route behavior.

---

### ~~Payouts~~ ✅
- [x] Load summary/history/methods in parallel with partial success.
- [x] Wire payout preview on amount/method changes.
- [x] Add saved method detail/actions.
- [x] Add set default, verify, delete/deactivate, metadata-only edit.
- [x] Add earnings summary/chart/ledger.
- [x] Route result history button to real history/detail.

---

### ~~Orders~~ ✅
- [x] Expand status enum metadata to backend statuses.
- [x] Add accept/reject/update/fulfill action sheet.
- [x] Add reject reason sheet.
- [x] Add tracking/carrier/estimated delivery fields.
- [x] Surface checklist update UI.
- [x] Replace barcode no-op with approved search/scanner/removal.

---

### ~~Uploads~~ ✅
- [x] Add `features/uploads`.
- [x] Add folder enum for avatar, item, chat, and support uploads.
- [x] Use upload URLs in Profile avatar update.
- [x] Add reusable picker/uploader widget for item/chat/support media.
- [x] Use upload URLs in Items request models.

---

### ~~Items~~ ✅
- [x] Resolve item category source.
- [x] Wire `POST /provider/inventory`.
- [x] Replace static media picker.
- [x] Remove or remap unsupported stock field.
- [x] Add edit/detail route for `GET/PATCH/DELETE /inventory/{id}`.

---

### Offers
- [x] Replace static selected item with inventory lookup picker.
- [x] Add required title field.
- [x] Add date/time pickers.
- [x] Wire create submit through `OffersController`.
- [x] Add offer detail/edit/delete actions.

---

### Business Info
- [x] Build full provider profile form.
- [x] Add business hours editor.
- [x] Add fulfillment methods selector.
- [x] Add store address form.
- [x] Save through `PATCH /provider/business-info` without response-only fields.

---

### Reviews And Chat
- [x] Fix review response submit label and API path.
- [x] Add review filters from filter-options API.
- [x] Add review pagination.
- [x] Move chat into `features/chat`.
- [x] Use upload URLs in Chat request models or hide unsupported media controls until upload attachments exist.
- [x] Rename Settings `Ratings & Chat` tile to Ratings.
- [x] Add separate Settings Chat tile routed to a chat thread list/entry screen.

---

### ~~History And Refunds~~ ✅
- [x] Research and separate Order History vs Performance Analytics responsibilities.
- [x] Remove unrelated/dummy analytics UI such as read-only save, no-op calendar/filter, and order-list widgets from Performance unless product confirms them.
- [x] Decide whether ratings analytics belongs in Performance or Ratings, then move/remove accordingly.
- [x] Parallelize history/performance analytics reads with partial success.
- [x] Wire order-history date/status/search/sort filters and performance range filters separately.
- [x] Remove read-only analytics save button.
- [x] Add refunds feature with list/detail/action/reject-reasons.

---

### ~~Support~~ ✅
- [x] Choose support behavior: static Help Center, external phone/email, and API-backed support chat.
- [x] Remove local-only contact success toast.
- [x] Wire Help Center row.
- [x] Use upload URLs in Support request models if support chat/form attachments are approved. Not applicable yet; no support attachment UI is approved.
- [x] Live verify Support after backend login/API changes settle.
  - 2026-07-03: blocked by backend auth. Both saved QA provider accounts returned `Invalid credentials` / `UnauthorizedException`, so no bearer token was available for `POST /api/v1/chats/threads`.
  - 2026-07-03: re-registered `shafiquecbl@gmail.com` successfully with fresh provider fields. Login now returns `EMAIL_NOT_VERIFIED`; verification email resend returned `delivery="EMAIL"`.
  - 2026-07-03: OTP `123456` verified the same-email provider account successfully. Login now returns `Provider account is pending Super Admin approval`, so support live verification still needs approval before bearer-token APIs can be called.
  - 2026-07-03 17:20 PKT: approval was rechecked, but both saved QA accounts now return `InternalServerError` from `POST /api/v1/auth/login`. Backend message references Prisma failing because column `users.is_verified` does not exist, so no bearer token is available for support/chat live verification.
  - 2026-07-04: backend login succeeded for `shafiquecbl@gmail.com`; support live verification passed. Existing `SUPPORT_CHAT` thread `cmr4lhtor001s0n4b0s0fbma1` was reused, a provider message was sent and re-fetched from `GET /api/v1/chats/threads/{id}/messages`, and the reopen selection picked the same thread despite 12 historical support threads.

---

### Production Sweep
- [x] Scan and resolve no-op handlers.
- [x] Standardize tab/filter controls across Orders, Refunds, Inventory, Offers, History, and other screens so selected state, radius, height, spacing, text weight, background, border, and scroll behavior are consistent.
- [x] Add a production contract test that blocks dummy data/factories/imports in `lib/`.
- [x] Remove initial dummy state from controllers and use skeleton/empty defaults.
- [x] Remove API failure dummy fallbacks from services and use empty/error/retry state.
- [x] Rename app-owned static navigation/help data so it is not dummy test data.
- [x] Delete unused production dummy data files/exports.
- [x] Run `fvm flutter test`.
- [x] Run `fvm flutter analyze`.
- [x] Update API/design audit docs after each completed slice.
