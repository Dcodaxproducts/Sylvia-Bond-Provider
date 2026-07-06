# Checklist: orders-api

> **Status:** 8/8 work areas done
> **Pattern:** Wire provider Orders API without leaking models into repos or raw API into controllers.
> **Correct pattern:** `OrdersController -> OrdersService -> OrdersRepo -> ApiClient`; repo accepts maps/primitives only; service parses envelopes; enums hold metadata only.

---

### Analysis
- [x] Read `.agent/brain/BRAIN.md`.
- [x] Read `.agent/skills/flutter/SKILL.md`.
- [x] Read `.agent/skills/flutter/architecture.md`.
- [x] Read `.agent/memory/decisions.md`.
- [x] Refreshed Swagger provider Orders endpoints from `https://gift.dcodax.net/docs-json`.
- [x] Live-checked approved QA provider list, summary, and reject reasons.

---

### test/features/orders/orders_api_integration_test.dart
- [x] Add repo endpoint contract for list/summary/detail/action/timeline/checklist/reject-reasons.
- [x] Add service parsing contract for list/summary/detail/action/timeline/checklist/reject-reasons.
- [x] Add controller contract for loading and mutating orders without raw API.
- [x] Verify red.

---

### lib/features/orders/data/model
- [x] Split plural/catch-all model files into focused files.
- [x] Add `models.dart` barrel only.
- [x] Add query/action/checklist/list/reject-reason/action-result models.
- [x] Move dummy fallback data under `data/model/dummy/`.
- [x] Remove old plural model barrels.

---

### lib/features/orders/data/repository
- [x] Add provider order endpoint constants.
- [x] Wire `OrdersRepo` / `OrdersRepoImpl` to `ApiClient`.
- [x] Keep repo input model-free and output `ApiResult<Response>`.

---

### lib/features/orders/domain/service
- [x] Parse provider order list and summary envelopes.
- [x] Parse detail/action/timeline/checklist/reject-reason envelopes.
- [x] Return dummy fallback on API failure only, not on successful empty lists.

---

### lib/features/orders/presentation
- [x] Update `OrdersController` to own loading state, summary, orders, selected details, timeline, checklist, and action state.
- [x] Keep UI form primitives out of the controller.
- [x] Keep existing P-05/P-06 widgets behavior stable.

---

### Documentation + Verification
- [x] Update provider API checklist.
- [x] Update docs/API notes, registry, decisions, learning log, and handoff.
- [x] Live-check Orders list/summary/reject-reasons with approved QA provider.
- [x] Document that detail/action/timeline/checklist live checks need a real provider order id.
- [x] Format changed Dart files.
- [x] Run analyze and full tests.
