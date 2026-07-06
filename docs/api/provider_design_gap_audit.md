# Provider Design/API Gap Audit

Last checked: 2026-06-29

Sources:

- Local design frames under `Gift shop/`
- Live Swagger JSON from `https://gift.dcodax.net/docs-json`
- Cross-check source: `http://167.253.157.71:3000/docs-json`
- Current feature screens under `lib/features/**/presentation/view/`

See also `docs/api/full_provider_feature_api_ui_audit.md` for the app-wide 2026-06-29
feature-by-feature API/UI/action audit. This file keeps the shorter design-gap view.

## Navigation Rules

- Dashboard is the only owner of `DashboardBottomNav`.
- Dashboard tab bodies must not show route-style back buttons, even when the design frame has a back arrow.
- Pushed route screens can keep route headers/back buttons.
- `CustomerReviewsScreen` is a Settings-pushed route, not a dashboard tab, so it must not render a fake bottom nav.

## Implemented Tab Bodies

| Tab | Screen | Current state | API state |
| --- | --- | --- | --- |
| Home | `HomeScreen` | Dashboard hub exists with shimmer and fallback data | `GET /api/v1/provider/dashboard` |
| Items | `ItemsScreen` | Inventory tab exists, add-item pushed route exists | List, stats, lookup, detail, status patch, delete layer exist |
| Orders | `OrdersScreen` | Assigned orders tab exists, detail and notifications pushed routes exist | List, summary, reject-reasons, detail, action, timeline, checklist layer exist |
| Offers | `OffersScreen` | Offers tab exists, create-offer pushed route exists | List, detail, create, update, delete layer exist |
| Settings | `SettingsScreen` | Profile hub exists without tab back button | Profile and business-info APIs exist |

## 2026-06-29 Payout API/Design Refresh

The Figma payout flow is too minimal for the live provider payout APIs. It needs additional
production states and actions before the payout feature can be considered complete.

| Area | Live API truth | Current design/app gap |
| --- | --- | --- |
| Initial payout load | `GET /provider/payouts/summary`, `GET /provider/payouts`, and `GET /provider/payout-methods` are independent reads. | Current service calls them one by one. Next pass should load them with `Future.wait` and merge partial successes into one `PayoutData`. |
| Earnings | Swagger exposes `GET /provider/earnings/summary`, `/chart`, and `/ledger`. | Current `EarningsScreen` still derives chart points from payout history and has no ledger/range design. |
| Request preview | `GET /provider/payouts/preview?amount=&payoutMethodId=` returns amount, fee, and net receive values. | `RequestPayoutScreen` shows hardcoded `$0.00` rows while the user edits amount. |
| Saved bank detail | `GET /provider/payout-methods/{id}` exists. | Tapping a saved method only selects it locally. There is no detail/action sheet or screen. |
| Saved bank edit | `PATCH /provider/payout-methods/{id}` only updates `accountHolderName`, `bankName`, and `isActive`. | UI must not pretend routing/account/account-type/country/currency are editable. Changing real bank details means add a new bank and delete the old method. |
| Saved bank actions | `PATCH /provider/payout-methods/{id}/default`, `DELETE /provider/payout-methods/{id}`, and `POST /provider/payout-methods/{id}/verify` exist. | No set-default, delete, verification, or inactive-state controls exist in the saved-method design. |
| Verification method | Verify enum is `STRIPE_CONNECT`, `PLAID`, `MANUAL`; `publicToken` is only needed for tokenized flows. | Current Add Payout Method screen collects raw bank fields and has no verification state/next-step design after creation. |
| Payout result | Payout request returns a created payout; history/detail APIs exist. | `view_payout_history` only pops the result screen instead of routing to history/detail. |

## Dummy Buttons / No Further Screen

| Location | Control | Current behavior | Required next decision |
| --- | --- | --- | --- |
| `HomeHeader` | Notification icon | No-op tap | Should open provider notifications or Orders notifications; backend notification endpoint is not in provider Swagger slice. |
| `OrdersScreen` | Barcode FAB | No-op tap | Needs product decision: scanner route, manual order lookup, or remove until scan API exists. |
| `OrderDetailsHeader` | More/kebab button | No-op tap | Needs action menu design and allowed backend actions. |
| `OrderNotificationsHeader` | Mark/read icon | No-op tap | Needs notification read API or local-only dismissal spec. |
| `PerformanceAnalyticsScreen` | Calendar/filter buttons | No-op tap | Should drive `fromDate/toDate`, range, and export filters. |
| `AnalyticsRatingsCard` | Save changes | No-op | Needs confirmation whether ratings analytics has editable settings. Current Swagger exposes analytics read endpoints only. |
| `CustomerReviewsScreen` | Filter button | No-op | Should open filter sheet using review filter-options API. |
| `CustomerReviewsScreen` | Load more | No-op | Should call paginated `GET /api/v1/provider/reviews`. |
| `ChatComposer` | Add/gallery/mic buttons | No-op | Needs chat attachment/media upload integration under `/api/v1/chats...`. |

## Screens Still UI-Local Or Partially Wired

| Screen | Gap |
| --- | --- |
| `AddItemScreen` | Submit validates locally and pops. Backend create requires `name`, `price`, `categoryId`; optional fields include description, short description, currency, image URLs, and variants. Current UI has `stockLimit`, but Swagger create does not expose stock. Category field is read-only placeholder. |
| `CreateOfferScreen` | Submit validates locally and pops. Backend create requires `itemId`, `title`, `discountType`, `discountValue`, and `startDate`. Current UI has static item/date widgets and no real title/item/date payload. |
| `AddPayoutMethodScreen` | Bank-account submit is now wired to `/api/v1/provider/payout-methods/bank-accounts` with account holder, bank name, account type, routing number, account number, country, and currency. Card payout remains unavailable because live Swagger does not expose provider card create/connect. |
| `RequestPayoutScreen` | Calls payout request API, but preview totals are static `$0.00`. Should call `/api/v1/provider/payouts/preview` as amount/method changes. |
| `PayoutMethodsScreen` | Lists methods and allows local selection only. Missing detail/action UI for edit display metadata, set default, verify, deactivate/delete, and empty state recovery. |
| `EarningsScreen` | Loads payout summary/history/methods, but not provider earnings summary/chart/ledger endpoints. Needs a revised earnings design with range selector, backend chart, ledger/history split, and no chart derivation from payout history. |
| `CustomerChatScreen` | Chat is local-only. Live Swagger has generic chat threads/messages/quick-replies/read/status endpoints. |
| `UserSettingsScreen` | Notification preferences are now wired to `GET/PATCH /api/v1/notifications/preferences`. Remaining mismatch is navigation: Settings profile row still opens notification settings instead of a dedicated edit-profile screen. |
| `ContactUsScreen` | Contact options/message form are local. No provider support-ticket endpoint found in current Swagger slice. |
| `PrivacyPolicyScreen` | Static app content, likely OK unless backend CMS endpoint is required. |

## Prototype UI To Remove Or Replace

These are visible controls that make the app feel clickable/finished but do not yet behave like production software.

| Priority | Area | Prototype / extra behavior | Production-ready replacement |
| --- | --- | --- | --- |
| P0 | Add Item media | `ItemMediaUpload` shows static tiles: Add Image, one hardcoded gift image, close icon, and gallery icon. Nothing opens camera/gallery, no files are selected, no upload state exists, and no `imageUrls` payload is built. | Use a real media picker/uploader component with selected-file preview, remove button, max-count rules, upload progress/error state, and serialized image URLs for inventory create/update. |
| P0 | Add Item category | Category is a read-only field with hardcoded `electronics` hint. | Replace with a real dropdown/search sheet. Confirm backend category source first: product/item category endpoint vs provider-business-categories. |
| P0 | Add Item submit | Save pops the route after local validation. It does not call create API. | Call controller create method only after the form maps to `CreateProviderInventoryItemDto`; show loading, API errors, and success state. |
| P0 | Create Offer item | `OfferItemSelectionCard` is a static selected item (`premium_saas_bundle`) with a chevron. | Use inventory lookup (`GET /api/v1/provider/inventory/lookup`) with search/empty/error states and store selected `itemId`. |
| P0 | Create Offer dates | `OfferDateFields` are read-only calendar-looking fields with no picker and no selected values. | Use date/time pickers, validate start/end rules, and serialize ISO dates. |
| P0 | Create Offer submit | Save pops locally and does not submit `itemId`, `title`, `discountType`, `discountValue`, `startDate`. | Add missing title/item/date fields and submit through `OffersController.createOffer`. |
| P0 | Respond to Review | Submit button text is `load_more_reviews`, which is wrong for a response form. Inline reply saves local state only. | Button should be `send_reply`/`update_response`; use provider review response create/update/delete APIs with loading/error states. |
| P0 | Request Payout preview | Payout amount, fee, and total are hardcoded `$0.00` while user edits amount. | Call `/api/v1/provider/payouts/preview` after debounced amount/method changes and render backend fee/net values. |
| P0 | Add Payout Method | Bank account creation is wired, and card payout is disabled because live Swagger exposes provider bank-account creation only. Remaining risk is that raw bank fields are collected directly and verification is not represented after create. | Confirm payment processor/tokenization requirements and verification flow before production release; keep card unavailable until backend supports it. |
| P0 | Saved payout method actions | Saved bank tile has only local select behavior. | Add method detail/action UI for set default, edit display metadata, verify, deactivate/delete, and explain that real account-number changes require adding a new bank. |
| P0 | Settings profile edit | Profile avatar has an edit pencil, but it is not tappable; Settings profile row opens notification settings, not edit profile. | Add dedicated Edit Profile route for `PATCH /api/v1/auth/me`, including avatar, first name, last name, phone, and validation. |
| Done | Business Info | Full Provider Profile/Business Info editor now owns form state, includes category dropdown, store address, business hours, fulfillment methods, and auto-accept. Save builds an edited `BusinessInfoRequestModel` and calls `PATCH /api/v1/provider/business-info`. | Re-check with live backend during API QA, especially accepted values for business hours and fulfillment methods. |
| P1 | Contact options | Call Support, Live Chat, Email Us cards show chevrons but have no tap behavior. Contact form shows local success toast only. | Either remove chevrons or wire call/email/chat/support-ticket flow. Message submit should be API-backed or clearly open an external support channel. |
| P1 | Customer Reviews filters | Filter button and Load More are no-op. | Use review filter-options, selected filters, paginated review fetch, loading footer, and empty states. |
| P1 | Customer Chat | Add/gallery/mic buttons are no-op; text messages are local-only; quick replies are dummy. | Implement `/api/v1/chats` thread/messages/read/status/quick-replies with attachment upload support or hide unsupported media controls. |
| P1 | Orders barcode FAB | Barcode FAB is no-op. | Implement scanner/manual lookup route, or remove the FAB until backend/product flow exists. |
| P1 | Order headers | Order detail more button and notifications mark-read button are no-op. | Add action menus/read-state API or remove controls. |
| P1 | Performance analytics | Calendar/filter buttons are no-op; ratings card has a Save Changes button on read-only analytics. | Use date range/filter sheet and remove read-only save action unless a real configurable setting exists. |
| P1 | Items search filter icon | Suffix icon looks like a filter button but currently just resets filters. | Either change icon to clear/reset with visible state, or implement a real filter/sort sheet. |
| P1 | Payout result | `view_payout_history` just calls `AppNav.back`, so it does not open history. | Push/replace with `PayoutHistoryScreen` or remove secondary action. |
| P1 | Payout initial loading | Payout summary, history, and methods are loaded sequentially. | Use `Future.wait` because these are independent reads; keep partial success behavior so one failed call does not discard other successful data. |
| P1 | Earnings chart/ledger | Current chart is derived from payout history. | Add provider earnings endpoints, range values, chart parsing, and ledger screen/section before treating Earnings as API-complete. |
| P2 | Home performance period | Weekly chip looks like a dropdown but does not change the chart period. | Add period selector backed by dashboard/performance query when endpoint supports it, or make it static text. |
| P2 | Static fallback data | Many API-backed services still keep dummy fallback for API failure. This is useful for offline design review, but risky if shown for authenticated production failures. | For production mode, prefer error/empty/retry states over design dummy data after failed API calls unless explicitly approved. |

## Extra Or Mismatched Fields

| Area | Extra / mismatch | Decision needed |
| --- | --- | --- |
| Add Item | `stockLimit` exists in UI, but `CreateProviderInventoryItemDto` does not expose a simple stock field. | Confirm whether stock belongs to variants, another endpoint, or should be removed from the create screen. |
| Add Payout Method | Card option is visible but unavailable; provider payout-method Swagger only has bank-account creation. | Keep disabled or get backend card/connect flow. |
| Saved bank edit | Update endpoint allows only `accountHolderName`, `bankName`, and `isActive`. | Design edit screen/sheet as "Edit payout method label/status", not "Edit bank account details". |
| History analytics ratings | Save Changes exists on a read-only analytics card. | Remove unless backend exposes editable analytics/rating settings. |
| Settings profile route | `profile` item opens notification `UserSettingsScreen`. | Replace with Edit Profile route; move notification settings under email/notifications row. |
| Contact form | Shows success toast without sending anything. | Either wire support endpoint/external email or mark unavailable. |
| Social auth | Social buttons explicitly show unavailable. | Acceptable only until OAuth/backend exchange is planned; do not silently enable. |

## Missing Screens From Designs

| Design area | Missing or mismatched app screen |
| --- | --- |
| Dashboard second frame | Full `Provider Profile` edit screen with business info, contact info, store address, business hours, fulfillment methods, and Save Changes. Current `BusinessInfoScreen` is much smaller and does not cover store address/hours/fulfillment editing. |
| Settings profile row | Dedicated edit-profile screen for `PATCH /api/v1/auth/me` (`firstName`, `lastName`, `phone`, `avatarUrl`). Current profile row opens `UserSettingsScreen`, which is notification preferences. |
| Settings | Dedicated Help Center screen. Settings data has `help_center`, but `_openItem` default ignores it. |
| P-08 order management | Many frames are not built: order pending list/detail accept-reject modal, accepted status, reject flow, cancelled/refund list/detail, refund request approve/reject/result, group gifts list/detail/fulfill/success. |
| Payout | Full empty-state method screen, method detail/actions, verification states, request preview loading/error states, earnings ledger, and success/failure modal matching the board need another pass. API exists for payout-method list/create/update/default/verify/delete, but card creation is not exposed. |
| Orders notification source | Standalone provider notifications list is not in Swagger. Current `OrderNotificationsScreen` is design/local fallback data. |

## Dropdowns / Selectable Values

| UI | Values/source |
| --- | --- |
| Signup business category | `GET /api/v1/provider-business-categories/lookup`; live examples include Gift Supplier, Florist, Experiences, Logistics. |
| Business info category | Same provider-business-categories lookup. Current field is read-only and must become a real dropdown before saving category changes. |
| Business info fulfillment methods | Swagger enum: `PICKUP`, `DELIVERY`. UI can offer Pickup, Delivery, Both by serializing one or both enum values. |
| Business hours | Backend accepts `businessHours`; UI needs day/time rows. Design shows full provider profile editing, not yet implemented. |
| Items filter tabs | Backend list status supports `ALL`, `ACTIVE`, `INACTIVE`, `PENDING`, `REJECTED`; local labels still include stock/draft concepts that are not directly in the provider inventory query. |
| Add item category | Backend create requires `categoryId`. Need confirm whether this should use product/item categories or provider business categories. Current provider Swagger slice only clearly exposes provider-business-categories lookup. |
| Offers discount type | Swagger enum: `PERCENTAGE`, `FIXED_AMOUNT`. Current selector matches this direction. |
| Offers item selection | Should come from `GET /api/v1/provider/inventory/lookup`. Current card is static. |
| Offers dates | Backend needs ISO `startDate`, optional `endDate`; current date fields are static display widgets. |
| Orders status tabs | Backend order query supports `ALL`, `PENDING`, `ACCEPTED`, `PROCESSING`, `PACKED`, `READY_TO_FULFILL`, `SHIPPED`, `OUT_FOR_DELIVERY`, `DELIVERED`, `COMPLETED`, `CANCELLED`, `REJECTED`, `REFUND_REQUESTED`, `REFUND_PROCESSING`, `REFUNDED`, `REFUND_REJECTED`. Current tab set is smaller. |
| Order detail status dropdown | Action DTO status enum: `PENDING`, `ACCEPTED`, `PROCESSING`, `PACKED`, `READY_FOR_PICKUP`, `SHIPPED`, `OUT_FOR_DELIVERY`, `DELIVERED`, `COMPLETED`, `CANCELLED`, `REJECTED`, `REFUNDED`. Need map `READY_TO_FULFILL`/`READY_FOR_PICKUP` carefully. |
| Order reject reasons | Use `GET /api/v1/provider/orders/reject-reasons`; DTO enum also lists `OUT_OF_STOCK`, `BUSINESS_CLOSED`, `CANNOT_DELIVER_TO_AREA`, `PRICING_ERROR`, `OTHER`. |
| History/performance ranges | Performance supports `TODAY`, `THIS_WEEK`, `THIS_MONTH`, `CUSTOM`; revenue chart supports `DAILY`, `WEEKLY`, `MONTHLY`. |
| Provider earnings summary | `range`: `LAST_7_DAYS`, `LAST_30_DAYS`, `LAST_90_DAYS`, `ALL_TIME`, `CUSTOM`; custom range also needs `fromDate`/`toDate`. |
| Provider earnings chart | `range`: `DAILY`, `WEEKLY`, `MONTHLY`; custom date query also supports `fromDate`/`toDate`. |
| Provider earnings ledger | `range`: `LAST_7_DAYS`, `LAST_30_DAYS`, `LAST_90_DAYS`, `ALL_TIME`, `CUSTOM`; `type`: `ALL`, `ORDER_EARNING`, `REFUND_DEDUCTION`, `PENALTY`, `PAYOUT`, `ADJUSTMENT`; `status`: `ALL`, `PENDING`, `AVAILABLE`, `PAID`, `FAILED`. |
| Payout history filters | Payout list status: `ALL`, `PENDING`, `PROCESSING`, `COMPLETED`, `FAILED`, `CANCELLED`; ranges: `ALL_TIME`, `LAST_30_DAYS`, `LAST_90_DAYS`, `CUSTOM`. |
| Bank account type | Swagger enum: `CHECKING`, `SAVINGS`, `CURRENT`, `OTHER`; current Add Payout Method form now uses this dropdown. |
| Payout method verification | Verification enum: `STRIPE_CONNECT`, `PLAID`, `MANUAL`. |
| Refund request action | Action enum: `APPROVE`, `REJECT`; reject reasons: `ITEM_DELIVERED_AS_DESCRIBED`, `NO_DAMAGE_EVIDENCE`, `REFUND_WINDOW_EXPIRED`, `NOT_COVERED_BY_POLICY`, `OTHER`. |
| Reviews filters | `GET /api/v1/provider/reviews/filter-options`; live response exposes ratings `5..1` and response filters `ALL`, `WITH_RESPONSE`, `WITHOUT_RESPONSE`. |
| Chat quick replies | `GET /api/v1/chats/quick-replies`; current quick replies are local dummy strings. |

## Suggested Next Implementation Order

1. Rework the payout design/API slice first: parallel initial payout load, request preview, method detail/actions, set default/delete/verify, metadata-only edit, history/result routing, and earnings summary/chart/ledger.
2. Remove or replace remaining P0 prototype UI before calling the app production-ready: Add Item media/category/submit, Create Offer item/date/submit, Respond Review label/API submit, and edit profile.
3. Add missing Settings edit-profile screen and wire `PATCH /api/v1/auth/me`.
4. Expand Business Info into the full Provider Profile design and wire real category, address, hours, and fulfillment controls.
5. Make Add Item submit live only after category source and stock/variant behavior are clarified.
6. Make Create Offer submit live after item lookup, title, and date pickers are real.
7. Replace Customer Reviews filter/load-more with API-backed pagination/filter sheets.
8. Plan chat as a separate `/api/v1/chats` phase.
9. Plan refund/group-gift/order-management P-08 screens as separate feature slices because they are much larger than the current History analytics route.
