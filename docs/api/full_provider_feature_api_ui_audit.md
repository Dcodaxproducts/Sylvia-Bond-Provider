# Full Provider Feature/API/UI Audit

Last checked: 2026-06-29

Sources:

- Live Swagger JSON from `https://gift.dcodax.net/docs-json`
- Cross-check source: `http://167.253.157.71:3000/docs-json`
- Current provider app files under `lib/features/`
- Existing design references under `Gift shop/`
- Existing per-feature docs/checklists under `docs/api/` and `.agent/plan/checklists/`

Note: `https://gift.dcodax.net/docs-json` briefly returned HTTP 502 during the audit. A final retry
on 2026-06-29 returned HTTP 200 and matched the IP-hosted Swagger JSON exactly
(`sha256: cb953c47858fe8c4869af4b649fe93d5c10e21d8a1fdefb7e0a9f1cf2f1441b5`).

## Audit Rules

- API exists means Swagger exposes the endpoint.
- App layer exists means `Repo -> Service -> Controller` has the method/data flow.
- UI wired means a visible user action calls the controller/service path with real payloads.
- A feature is not production-ready while a visible button is no-op, local-only, or backed by dummy
  state without an explicit unavailable state.

## Active Feature Map

| Feature | Screens | API layer | Current state |
| --- | --- | --- | --- |
| Auth | Login, signup wizard, forgot, OTP, reset, success | Yes | Mostly wired; missing visible account/session management UI. |
| Categories | No standalone screen | Yes | Used by signup category dropdown. |
| Dashboard | Bottom-nav shell | Local only | Correct shell ownership; no API expected here. |
| Home | Home dashboard tab | Yes | Dashboard API wired; notification and chart period remain UI gaps. |
| Items | Inventory, Add Item | Partial | List/stats/detail/update/delete wired; create UI is local-only. |
| Offers | Offers list, Create Offer | Partial | List/create/update/delete layer exists; create UI is still local/static. |
| Orders | Assigned Orders, Details, Notifications | Partial | List/summary/detail/action/timeline/checklist layer exists; many actions/statuses missing. |
| History | Order history/performance, analytics | Partial | Read APIs wired; filters/export/action controls are incomplete. |
| Ratings | Reviews, Respond, Chat | Partial | Reviews/responses wired; chat remains local-only. |
| Payouts | Earnings, methods, add method, history, request, result | Partial | Bank create/request wired; preview/method actions/earnings APIs missing in UI. |
| Settings | Hub, business info, password, contact, privacy, notifications | Partial | Profile/business APIs exist; edit profile missing, business form incomplete, contact/local settings gaps. |
| Splash | Splash/session restore | Yes | Token validation through `auth/me` exists; config endpoint is non-provider shared. |
| Language/Theme | Local settings | Local only | Local persistence is acceptable unless backend profile preferences become required. |

## Feature Details

### Auth And Splash

Live APIs:

- `POST /api/v1/auth/providers/register`
- `POST /api/v1/auth/login`
- `POST /api/v1/auth/refresh`
- `POST /api/v1/auth/logout`
- `GET/PATCH /api/v1/auth/me`
- Forgot/reset/verify/resend OTP endpoints
- Sessions/delete account/cancel deletion endpoints

Current app:

- Login, provider register, forgot password, reset password, email verification, resend verification,
  change password, logout, `auth/me`, sessions, session deletion, logout-all, delete account, and
  cancel deletion exist in repo/service/controller.
- Splash restores a stored provider session by calling `auth/me` before navigation.
- Signup category dropdown uses `CategoryController`, not Auth repository leakage.

Gaps:

- No visible session management screen despite `/auth/sessions`, logout-all, and delete-session APIs.
- No visible delete-account/cancel-deletion flow.
- `PATCH /auth/me` is available, but Settings has no dedicated Edit Profile screen.
- Social login buttons correctly show unavailable; keep disabled until backend OAuth exchange exists.

Priority:

- P0: Add Edit Profile route for `PATCH /auth/me`.
- P1: Add account/session management if required for production settings.

### Categories

Live APIs:

- `GET /api/v1/provider-business-categories/lookup`
- Admin-style list/create/update/delete also exist, but provider app should normally use lookup only.

Current app:

- Category repo/service/controller fetch active lookup categories.
- Signup category dropdown is wired to `CategoryController`.

Gaps:

- Business Info category field is still not a real dropdown backed by the category controller.
- Add Item category source is unresolved: inventory create requires `categoryId`, but the correct
  category source may be gift categories, provider business categories, or another product category
  UX decision.

Priority:

- P0: Use a real category picker anywhere a required `categoryId` or `businessCategoryId` is saved.

### Dashboard And Home

Live APIs:

- `GET /api/v1/provider/dashboard`

Current app:

- Dashboard is a shell only. That is correct.
- Home service calls provider dashboard and parses provider, operational summary, metrics, performance,
  and recent orders.
- Initial shimmer exists before data/fallback render.

Gaps:

- Home notification icon is `onTap: () {}`.
- Performance period chip looks interactive but does not change query/data.
- Add Item/Create Offer buttons route to screens whose submit flows are still incomplete.
- Dashboard/home fallback dummy data is still used after API failure; acceptable for design review, risky
  for production without an error/retry state.

Priority:

- P1: Notification route or remove icon until notifications are implemented.
- P1: Period selector only if dashboard/performance endpoint supports it; otherwise make it static.

### Items / Inventory

Live APIs:

- `GET/POST /api/v1/provider/inventory`
- `GET /api/v1/provider/inventory/stats`
- `GET /api/v1/provider/inventory/lookup`
- `GET/PATCH/DELETE /api/v1/provider/inventory/{id}`

Create requires:

- `name`, `price`, `categoryId`
- Optional `description`, `shortDescription`, `currency`, `imageUrls`, `variants`

Current app:

- List, stats, lookup, detail, availability patch, and delete exist in repo/service/controller.
- Inventory search/filter is local controller state over loaded items.
- Add Item screen owns form controllers and validates locally.

Gaps:

- `POST /provider/inventory` is missing from repo/service/controller.
- Add Item submit still validates and `AppNav.back()` only.
- Add Item media picker is static/dummy. It does not select files, upload, or produce `imageUrls`.
- Add Item category is hardcoded/read-only placeholder, but backend requires `categoryId`.
- UI has `stockLimit`, but create/update DTO has variants and availability/status, not simple stock.
- Inventory filter tabs do not cover full backend status set precisely.
- Search/filter icon currently resets filters; it looks like a filter action.
- No edit item screen/detail action using `GET/PATCH /inventory/{id}` beyond availability toggle.

Priority:

- P0: Resolve category source and media upload flow.
- P0: Add create endpoint through the proper layers and wire Add Item submit.
- P1: Add edit item/details screen and filter/sort sheet.

### Offers

Live APIs:

- `GET/POST /api/v1/provider/offers`
- `GET/PATCH/DELETE /api/v1/provider/offers/{id}`

Create requires:

- `itemId`, `title`, `discountType`, `discountValue`, `startDate`
- Optional `description`, `endDate`, `eligibilityRules`, `isActive`

Current app:

- Repo/service/controller supports list, detail, create, update, delete.
- Offers list displays active/scheduled groups.
- Create Offer route exists and owns form primitives.

Gaps:

- Create Offer submit validates locally and `AppNav.back()` only.
- Static selected item card; no inventory lookup/search and no `itemId` selection.
- No title field despite backend requiring `title`.
- Date fields are static/read-only display widgets; no date/time picker or ISO serialization.
- No visible edit/delete/status action for existing offers.
- Offer filters/status UI is incomplete compared with backend statuses.

Priority:

- P0: Add inventory lookup item picker, title, date picker, and submit through `OffersController.createOffer`.
- P1: Add edit/delete/status actions for existing offers.

### Orders

Live APIs:

- `GET /api/v1/provider/orders`
- `GET /api/v1/provider/orders/summary`
- `GET /api/v1/provider/orders/reject-reasons`
- `GET /api/v1/provider/orders/{id}`
- `POST /api/v1/provider/orders/{id}/action`
- `GET /api/v1/provider/orders/{id}/timeline`
- `GET/PATCH /api/v1/provider/orders/{id}/checklist`
- History/analytics/recent/export endpoints

Backend statuses include:

- `ALL`, `PENDING`, `ACCEPTED`, `PROCESSING`, `PACKED`, `READY_TO_FULFILL`, `SHIPPED`,
  `OUT_FOR_DELIVERY`, `DELIVERED`, `COMPLETED`, `CANCELLED`, `REJECTED`,
  `REFUND_REQUESTED`, `REFUND_PROCESSING`, `REFUNDED`, `REFUND_REJECTED`

Current app:

- Orders list and summary are loaded.
- Detail opens and can load detail/timeline.
- Status dropdown calls action endpoint with status.
- Checklist layer exists.

Gaps:

- `AssignedOrderStatus` only has pending, processing, shipped, completed.
- Accept/reject flow is missing.
- Reject reasons API exists but has no visible reject modal/sheet.
- Barcode FAB is no-op.
- Order detail more button is no-op.
- Notifications screen is local dummy data; mark/read icon is no-op.
- Checklist UI is not surfaced even though API exists.
- Carrier/tracking/estimated delivery fields exist in DTO but are not collected when status requires them.
- `READY_TO_FULFILL` vs `READY_FOR_PICKUP` needs explicit mapping.
- Refund request APIs exist under `/provider/refund-requests`, but no provider app screens use them.

Priority:

- P0: Expand order status/action design for accept, reject, process, ship, deliver, complete.
- P0: Add reject reason flow.
- P1: Checklist UI, tracking fields, notifications integration, scanner/manual lookup decision.
- P1/P2: Refund request screens as a separate slice.

### History / Analytics

Live APIs:

- `GET /api/v1/provider/orders/history`
- `GET /api/v1/provider/orders/performance`
- `GET /api/v1/provider/orders/analytics/revenue`
- `GET /api/v1/provider/orders/analytics/ratings`
- `GET /api/v1/provider/orders/recent`
- `GET /api/v1/provider/orders/export`

Current app:

- Service loads order history, recent orders, performance, revenue, and ratings analytics.
- Export method exists in controller.

Gaps:

- Service calls history/recent/performance/revenue/ratings sequentially; these are independent reads
  and can be parallelized with partial success handling.
- History status enum is much smaller than backend status set.
- Calendar/filter buttons in analytics are no-op.
- Ratings analytics card has `Save Changes` button even though endpoint is read-only analytics.
- Export action exists in controller but is not clearly surfaced in UI.

Priority:

- P1: Real range/filter controls and remove read-only save action.
- P1: Parallelize independent analytics reads.
- P2: Export UX.

### Ratings / Reviews / Chat

Live APIs:

- `GET /api/v1/provider/reviews/summary`
- `GET /api/v1/provider/reviews/filter-options`
- `GET /api/v1/provider/reviews`
- `GET /api/v1/provider/reviews/{id}`
- `POST/PATCH/DELETE /api/v1/provider/reviews/{id}/response`
- Generic chat APIs under `/api/v1/chats...`

Current app:

- Reviews summary/filter/reviews load through service.
- Inline reply and Respond route call create/update response APIs.
- Delete response exists in controller/service but has no obvious UI affordance.
- Customer Chat route is local-only.

Gaps:

- Reviews filter button is no-op.
- Load More is no-op.
- Respond form primary button text is `load_more_reviews`, which is wrong.
- Chat composer add/gallery/mic buttons are no-op.
- Sending chat messages only appends local messages; no `/chats` thread/message integration.
- Quick replies are dummy/local despite `GET /chats/quick-replies`.
- No mark-read/status/chat thread lifecycle integration.

Priority:

- P0: Fix Respond button label and ensure reply/update/delete UX is complete.
- P1: Review filter/load-more pagination.
- P1/P2: Chat API integration as separate feature slice.

### Payouts / Earnings

Live APIs:

- Payout summary/history/preview/request/detail/action
- Payout methods list/create bank/detail/update metadata/delete/default/verify
- Earnings summary/chart/ledger

Current app:

- Payout summary/history/methods load.
- Bank-account create is UI-wired.
- Request payout submit is UI-wired.

Gaps:

- Summary/history/methods load sequentially but are independent.
- Request preview rows are hardcoded `$0.00`.
- Payout methods list only supports local selection; no method detail/actions.
- Saved-bank edit must be metadata-only (`accountHolderName`, `bankName`, `isActive`).
- Set default/delete/verify APIs are not visible in UI.
- Earnings endpoints are not used; chart still derives from payout history fallback.
- Payout result “view history” only pops.
- Payout history filters do not cover `PROCESSING` and `CANCELLED`.

Priority:

- P0: Preview-on-change and method actions.
- P1: Earnings summary/chart/ledger.
- P1: Parallelize initial payout reads.

### Settings / Profile / Business Info

Live APIs:

- `GET/PATCH /api/v1/auth/me`
- `GET/PATCH /api/v1/provider/business-info`
- `GET/PATCH /api/v1/notifications/preferences`
- Notification list/read/action endpoints

Current app:

- Settings loads its hub structure only; profile, business info, and notification preferences load in their own pushed routes.
- Business Info now has a full provider profile editor and save calls `BusinessInfoController.updateBusinessInfo`.
- Change Password calls auth change-password.
- User Settings loads notification preferences and saves provider preference groups with `/notifications/preferences`.

Gaps:

- Contact form only shows local success toast.
- Help Center settings item has no route.
- Profile avatar edit pencil is not tappable/upload-backed.

Priority:

- P0: Dedicated Edit Profile screen.
- P1: Full Provider Profile/Business Info editor.
- P2: Contact/help support decision.

### Uploads / Media

Live APIs:

- `POST /api/v1/uploads/presigned-url`
- `POST /api/v1/uploads/complete`
- `GET/DELETE /api/v1/uploads/{id}`

Current app:

- No shared upload/media flow is wired.
- Add Item media and profile/avatar/logo use placeholders/static assets.

Gaps:

- Need upload component before Add Item media, profile avatar, provider logos, chat attachments, and
  review/chat media can be production-ready.

Priority:

- P0 for Add Item/API create.
- P1 for profile/business/chat attachments.

### Language / Theme

Current app:

- Local-only persistence via repositories is appropriate.

Gaps:

- If backend profile preferences later include language/theme, add explicit API support. No current
  production blocker.

## Cross-Feature Technical Findings

| Finding | Impact | Fix direction |
| --- | --- | --- |
| Several services make independent API calls sequentially. | Slower first load for payouts, ratings, history, orders/items pairs. | Use `Future.wait` where calls are independent, while preserving partial success. |
| Dummy fallback still appears on API failure. | Good for design review, risky in production because failed data can look real. | Add error/empty/retry states; use dummy only in tests/design mode or after explicit product approval. |
| No-op controls remain visible. | Users can tap controls with no result. | Remove, disable with explanation, or wire to API. |
| Create/edit forms often lack backend-required fields. | Submit cannot be real even when controller methods exist. | Redesign forms from DTO requirements, then style to Figma. |
| Upload/media is missing globally. | Blocks Add Item, profile avatar/logo, chat attachments. | Build shared upload flow once, then use it per feature. |
| Some enums are narrower than Swagger. | Filters/actions omit valid backend states. | Expand enums or add feature-specific filter/action enums from Swagger values. |

## Recommended Implementation Order

1. Build shared upload/media infrastructure because it blocks Add Item and profile media.
2. Complete Add Item create flow: category picker, media upload, backend payload, submit state.
3. Complete Create Offer flow: item lookup, title, date pickers, backend submit.
4. Complete payout production actions: preview, method actions, earnings, parallel loading.
5. Add Settings Edit Profile and full Business Info editor.
6. Expand Orders actions/statuses: accept/reject, reject reasons, tracking/checklist.
7. Finish Ratings review response UX and review pagination/filtering.
8. Integrate Chat as its own slice.
9. Decide Home/Orders notification routes and list/read behavior.
10. Replace remaining production dummy fallback/no-op controls with empty/error/unavailable states.
