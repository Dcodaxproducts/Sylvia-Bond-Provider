# Navigation/API Gap Audit

Last checked: 2026-06-29

Sources:

- Current app route/tap map under `lib/features/**/presentation/`
- Live Swagger JSON from `https://gift.dcodax.net/docs-json`
- Design references under `Gift shop/`

## Main Finding

The Settings Profile navigation is wrong. `SettingsScreen._openItem()` currently sends `profile` to
`UserSettingsScreen`, but `UserSettingsScreen` is now notification preferences. The available API for the
Profile row is `PATCH /api/v1/auth/me`, so it needs a dedicated Edit Profile screen.

Correct direction:

- `profile` -> new `EditProfileScreen`
- `email` or a renamed notification row -> `UserSettingsScreen`
- Keep `UserSettingsScreen` focused on notification preferences.

## Settings Navigation

| Current item | Current route | API available | Required screen/action | Priority |
| --- | --- | --- | --- | --- |
| `profile` | `UserSettingsScreen` | `GET/PATCH /api/v1/auth/me`; upload folders include `provider-avatars` | Add `EditProfileScreen` for first name, last name, phone, avatar URL/display. Keep avatar upload disabled or placeholder until shared upload is built. | P0 |
| `email` under Notifications | No route; falls through default | `GET/PATCH /api/v1/notifications/preferences` | Route this item to `UserSettingsScreen`, or rename it to `notification_preferences` and route there. | P0 |
| `business_information` | `BusinessInfoScreen` | `GET/PATCH /api/v1/provider/business-info` | Existing route is valid but incomplete. Needs store address, business hours, fulfillment methods, auto accept, category dropdown. | P1 |
| `help_center` | No route; falls through default | No help-center/CMS endpoint found. Chat supports `SUPPORT_CHAT`; uploads support `provider-support-attachments` and `support-chat-attachments`. | Either add static Help Center, open support chat, or remove the row until product decides. | P1 |
| `contact_us` | `ContactUsScreen` | No direct support-ticket endpoint found. Chat supports `SUPPORT_CHAT`. | Convert contact form to support chat/external email, or make it clearly local/external. | P1 |
| `password` | `ChangePasswordScreen` | `PATCH /api/v1/auth/change-password`; sessions APIs also exist. | Current password route is fine. Add session management separately if needed. | P2 |
| logout/account management | Logout button only | `GET /auth/sessions`, `POST /auth/sessions/logout-all`, `DELETE /auth/sessions/{id}`, `DELETE /auth/account`, `POST /auth/cancel-deletion` | Missing Account/Sessions screen if production requires device/session control and delete-account flow. | P2 |

Profile update API body:

```json
{
  "firstName": "Julian",
  "lastName": "Rivers",
  "phone": "+15551234567",
  "avatarUrl": "https://cdn.yourdomain.com/provider-avatars/julian.png"
}
```

## Notifications Navigation

| Current control | Current behavior | API available | Required screen/action | Priority |
| --- | --- | --- | --- | --- |
| Home bell | No-op | `GET /notifications`, `GET /notifications/summary`, read-all/read/action APIs | Add a shared `NotificationsScreen` feature. Home bell opens all notifications. | P0 |
| Orders bell | Opens local `OrderNotificationsScreen` | Same `GET /notifications`, with `type=ORDER`; read APIs | Replace local order dummy notifications with shared `NotificationsScreen(type: ORDER)` or wire `OrderNotificationsScreen` to real API. | P1 |
| Order notifications mark-read | No-op | `PATCH /notifications/read-all`, `PATCH /notifications/{id}/read` | Wire mark-read to API or remove icon. | P1 |

Notification list query supports:

- `filter`: `ALL`, `UNREAD`, `BIRTHDAYS`, `DELIVERIES`, `NEW_CONTACTS`
- `type`: `BIRTHDAY_REMINDER`, `GIFT_DELIVERED`, `NEW_CONTACT_AVAILABLE`, `PROMOTIONAL`, `BROADCAST`, `SYSTEM`, `SECURITY`, `ORDER`
- `isRead`, `groupByDate`, `sortOrder`

## Orders Navigation / Missing Screens

| Current control | Current behavior | API available | Required screen/action | Priority |
| --- | --- | --- | --- | --- |
| Barcode FAB | No-op | No dedicated scanner/lookup endpoint found. Orders list supports search/status filters. | Product decision: remove FAB, build manual lookup/search, or scanner that searches known order IDs locally/API-side. | P1 |
| Order details more | No-op | Order action/checklist/timeline/refund APIs | Add action sheet for acceptable actions: accept/reject/update status/fulfill, reject reasons, checklist, timeline, refund handoff. | P0/P1 |
| Process/details buttons | Open details | `POST /provider/orders/{id}/action` | Detail screen must collect action-specific fields: reject reason, carrier/tracking, estimated delivery, notify customer. | P0 |
| Refund flow | No screen | `/provider/refund-requests` list/summary/detail/action/reject-reasons | Missing provider refund requests feature/screens. | P1 |

Order action DTO supports:

- `action`: `ACCEPT`, `REJECT`, `UPDATE_STATUS`, `FULFILL`
- `status`: `PENDING`, `ACCEPTED`, `PROCESSING`, `PACKED`, `READY_FOR_PICKUP`, `SHIPPED`, `OUT_FOR_DELIVERY`, `DELIVERED`, `COMPLETED`, `CANCELLED`, `REJECTED`, `REFUNDED`
- `reason`: `OUT_OF_STOCK`, `BUSINESS_CLOSED`, `CANNOT_DELIVER_TO_AREA`, `PRICING_ERROR`, `OTHER`
- `carrier`, `trackingNumber`, `estimatedDeliveryAt`, `dispatchAt`, `notifyCustomer`

## History / Analytics Navigation

| Current control | Current behavior | API available | Required screen/action | Priority |
| --- | --- | --- | --- | --- |
| Analytics calendar button | No-op | Performance/revenue endpoints support `range`, `fromDate`, `toDate` | Add date/range picker sheet. | P1 |
| Recent orders filter | No-op | History endpoint supports status/search/date/sort | Add filter/sort sheet. | P1 |
| Ratings analytics Save Changes | No-op on read-only analytics | Ratings analytics endpoint is read-only | Remove button unless backend adds editable settings. | P1 |
| Export | Controller method exists but not clearly surfaced | `GET /provider/orders/export` | Add export action if product wants CSV download/share. | P2 |

## Reviews / Chat Navigation

| Current control | Current behavior | API available | Required screen/action | Priority |
| --- | --- | --- | --- | --- |
| Reviews filter | No-op | `GET /provider/reviews/filter-options`, paginated reviews | Add filter sheet and reload reviews. | P1 |
| Load more reviews | No-op | `GET /provider/reviews?page=&limit=` | Add pagination footer. | P1 |
| Review chat | Opens local chat | `/api/v1/chats` thread/messages/read/status/quick-replies | Integrate chat as a separate slice. | P1/P2 |
| Chat add/gallery/mic | No-op | Upload folders include `chat-attachments` | Hide media controls until shared upload/chat attachments are implemented. | P2 |

## Payout Navigation

| Current control | Current behavior | API available | Required screen/action | Priority |
| --- | --- | --- | --- | --- |
| Saved payout method tap | Local selection only | method detail/update/delete/default/verify | Add method detail/action sheet. | P0/P1 |
| Request payout preview | Static fee/net rows | `GET /provider/payouts/preview` | Preview on amount/method change. | P0 |
| View payout history on result | `AppNav.back` | `GET /provider/payouts`, `GET /provider/payouts/{id}` | Route to history or payout detail. | P1 |
| Earnings chart/ledger | Not using earnings APIs | `/provider/earnings/summary`, `/chart`, `/ledger` | Add earnings data source and ledger/range UI. | P1 |

## Items / Offers Navigation

| Current screen/control | Current behavior | API available | Required screen/action | Priority |
| --- | --- | --- | --- | --- |
| Add Item submit | Local validate/pop | `POST /provider/inventory` | Add create flow after category/media decisions. | P0 |
| Add Item media | Static/dummy | uploads: `provider-item-images` | Needs shared upload/media infrastructure. | P0 |
| Item detail/edit | Partial/missing | `GET/PATCH/DELETE /provider/inventory/{id}` | Add item details/edit screen. | P1 |
| Create Offer submit | Local/static | `POST /provider/offers` | Add item picker, title, date picker, submit. | P0 |
| Offer edit/delete | Missing from visible UI | `GET/PATCH/DELETE /provider/offers/{id}` | Add offer detail/action/edit route. | P1 |

## Recommended Order

1. Fix Settings navigation: `profile` -> Edit Profile, `email/notifications` -> User Settings.
2. Add shared real Notifications screen for Home bell and Orders bell.
3. Add Orders action sheet/reject/status/checklist surfaces.
4. Add Payout method action sheet and request preview routing.
5. Add Reviews filter/load-more.
6. Add Help/Contact decision: support chat, static help, or remove.
7. Start larger dependent flows: Add Item, Create Offer, upload/media, chat attachments.
