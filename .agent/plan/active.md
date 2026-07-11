# Active Plan

> Current task being worked on. One plan at a time.
> AI creates this before starting work on tasks touching 3+ files.

<!-- Example:
## Build CartScreen
**Started:** 2026-03-18
**Scope:** Cart UI with quantity selector, remove item, checkout button

### Steps
- [x] Create CartController with cart state
- [x] Create CartService with API calls
- [ ] Build CartScreen UI using AppCard, AppButton
- [ ] Add quantity selector widget
- [ ] Connect to checkout flow via AppNav
- [ ] Run dart analyze, fix all warnings

### Notes
- Reuse AppQuantitySelector from widgets registry
- Cart total calculation goes in controller, not view
-->

## Provider Production Readiness
**Started:** 2026-06-29
**Status:** Complete
**Scope:** Convert the provider app from design/API prototype into production-ready, UI-wired feature slices with correct feature ownership.

### Steps
- [x] Consolidate full provider API/UI/design audits.
- [x] Create master implementation plan.
- [x] Create tracked execution checklist.
- [x] Task 1: Settings architecture boundary cleanup.
- [x] Task 2: Edit Profile route and `PATCH /auth/me`.
- [x] Task 3: Notifications feature.
- [x] Task 4: Payouts production actions.
- [x] Task 5: Orders actions/checklist/timeline.
- [x] Task 6: Uploads infrastructure.
- [x] Task 7: Items create/edit production flow.
- [x] Task 8: Offers create/edit production flow.
- [x] Task 9: Business Info full provider profile.
- [x] Task 10: Reviews and Chat split.
- [x] Task 10A: Settings Ratings and Chat tile split.
- [x] Task 11: History analytics and Refunds.
- [x] Task 12: Support/help decision.
- [x] Task 13: Production cleanup and regression sweep.

### Notes
- Plan: `docs/superpowers/plans/2026-06-29-provider-production-readiness.md`.
- Checklist: `.agent/plan/checklists/provider-production-readiness.md`.
- First implementation slice should be architecture cleanup, not more API work inside Settings.
- Settings is a hub only; profile, business info, notifications, support, payouts, ratings, chat, refunds, uploads, orders, items, offers, and history own their own data/domain/presentation layers.
- Uploads infrastructure now has a reusable picker. Items now consumes uploaded URLs; Chat/Support still need to consume emitted upload URLs inside their own request models if those attachment flows are approved.
- Offers create/edit flow now consumes inventory lookup, title, discount, date, and active state. Create uses `OffersController.createOffer`; edit opens from detail, pre-fills from `GET /offers/{id}`, and updates through `OffersController.updateOffer`.
- Ratings and Chat are separate feature/API slices. Settings still needs a visible split: rename the combined Ratings & Chat tile to Ratings, then add a separate Chat tile that opens a chat thread list/entry screen.
- History filters are wired: order-history status/search/date/sort filters call the order history query path, and analytics range chips call performance/revenue range queries. Refund Requests now has its own feature slice with list, summary, detail, reject reasons, and approve/reject actions.
- Support live verification completed on 2026-07-04 after backend login recovered. The approved Gmail provider reused existing support thread `cmr4lhtor001s0n4b0s0fbma1`, sent a provider message, re-fetched it from messages, and reopen selection chose the same thread.

## Provider API Contract Refresh
**Started:** 2026-07-09
**Status:** Complete
**Scope:** Align the app with backend Swagger updates: category lookup route migration, provider register DTO changes, business-info PATCH field removals, and new provider documents APIs.

### Steps
- [x] Verify updated Swagger and live lookup route behavior.
- [x] Identify affected endpoints, DTOs, screens, feature layers, and tests.
- [x] Create detailed implementation plan.
- [x] Create simple-first execution checklist.
- [x] Phase 1: Category lookup route migration.
- [x] Phase 2: Live access check for gift categories — blocked by provider-role HTTP 403.
- [x] Phase 3: Provider register DTO refresh.
- [x] Phase 4: Business Info PATCH cleanup.
- [x] Phase 5: Provider Documents API layer.
- [x] Phase 6: Document upload support.
- [x] Phase 7: Provider Documents UI and Settings route.
- [x] Phase 8: Docs, handoff, full verification.

### Notes
- Plan: `docs/superpowers/plans/2026-07-09-provider-api-contract-refresh.md`.
- Checklist: `.agent/plan/checklists/provider-api-contract-refresh-20260709.md`.
- `/api/v1/provider-business-categories/lookup` and `/api/v1/gift-categories/lookup` now return 404.
- Provider business category dropdowns should use `/api/v1/provider-business-categories?lookup=true`.
- Gift category dropdown access requires provider-token verification because Swagger marks gift categories as admin-protected.
- Provider register now requires `firstName` and `lastName`; `name` and `autoAcceptOrders` are no longer in the DTO.
- Business Info PATCH no longer accepts `serviceArea`, `headquarters`, `website`, `storeAddress`, `businessHours`, or `autoAcceptOrders`.
- New documents feature should own provider document APIs; Settings should only route to it.
- All eight implementation phases are complete. Provider gift-category lookup remains an external backend RBAC blocker.
