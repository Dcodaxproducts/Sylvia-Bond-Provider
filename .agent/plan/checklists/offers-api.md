# Checklist: offers-api

> **Status:** 7/7 files done
> **Pattern:** Wire provider offers API without leaking models into repos or form primitives into controllers.
> **Correct pattern:** `OffersController -> OffersService -> OffersRepo -> ApiClient`; repo maps/primitives only; `models.dart` barrel only.

---

### Analysis
- [x] Read `.agent/brain/BRAIN.md`.
- [x] Read `.agent/skills/flutter/SKILL.md`.
- [x] Read `.agent/skills/flutter/architecture.md`.
- [x] Read `.agent/memory/decisions.md`.
- [x] Refreshed Swagger offers endpoints and schemas from `https://gift.dcodax.net/docs-json`.
- [x] Confirmed create DTO requires `itemId`, `title`, `discountType`, `discountValue`, and `startDate`.
- [x] Confirmed current `CreateOfferScreen` cannot yet submit honestly because item/title/dates are not real input state.

---

### ~~test/features/offers/offers_architecture_test.dart~~ ✅
- [x] Add failing test that rejects `offer_models.dart` and requires focused model files plus `models.dart` barrel.
- [x] Verify red.

---

### ~~test/features/offers/offers_api_integration_test.dart~~ ✅
- [x] Add failing repo tests for list/detail/create/update/delete endpoint usage.
- [x] Add failing service tests for list/detail/create/update/delete parsing.
- [x] Add failing controller tests for load/detail/create/update/delete state.
- [x] Verify red.

---

### ~~lib/features/offers/data/model/~~ ✅
- [x] Split `offer_models.dart` into focused files.
- [x] Add `OfferListModel`, `OfferQueryModel`, `OfferRequestModel`, and `OfferModel`.
- [x] Move dummy fallback data to `data/model/dummy/offers_data.dart`.
- [x] Keep `models.dart` as a barrel only.

---

### ~~lib/features/offers/data/repository + domain/service~~ ✅
- [x] Add provider offers endpoint constants.
- [x] Update `OffersRepo` / `OffersRepoImpl` to call provider offers endpoints through `ApiClient`.
- [x] Update `OffersService` / `OffersServiceImpl` to parse envelopes and serialize request models.
- [x] Keep repo input model-free.

---

### ~~lib/features/offers/presentation~~ ✅
- [x] Update `OffersController` to own loading state, loaded offers, selected detail, and create/update/delete use cases.
- [x] Keep `CreateOfferScreen` local-only until item/title/date inputs are real.
- [x] Update existing Offers widget tests to use fake service instead of needing `ApiClient`.

---

### ~~Verification + Docs~~ ✅
- [x] Format changed Dart files.
- [x] Run analyze and Offers/dashboard regressions.
- [x] Live-check list endpoint with approved QA provider.
- [x] Update provider API checklist, registry, decisions, learning log, and handoff.
