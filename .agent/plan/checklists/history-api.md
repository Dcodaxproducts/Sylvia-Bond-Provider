# Checklist: history-api

> **Status:** 7/7 work areas done
> **Pattern:** Wire provider History/Analytics API without leaking models into repos or raw API into controllers.
> **Correct pattern:** `HistoryController -> HistoryService -> HistoryRepo -> ApiClient`; repo accepts maps/primitives only; service parses envelopes; models stay focused; UI keeps using `HistoryData`.

---

### Analysis
- [x] Read `.agent/brain/BRAIN.md`.
- [x] Read `.agent/skills/flutter/SKILL.md`.
- [x] Read `.agent/skills/flutter/architecture.md`.
- [x] Read `.agent/memory/decisions.md`.
- [x] Refreshed Swagger provider history/analytics endpoints from `https://gift.dcodax.net/docs-json`.
- [x] Live-checked approved QA provider history, performance, revenue analytics, ratings analytics, recent orders, and export.

---

### test/features/history/history_api_integration_test.dart
- [x] Add repo endpoint contract for history/performance/revenue/ratings/recent/export.
- [x] Add service parsing contract for backend envelopes into `HistoryData`.
- [x] Add controller loading/filtering/export contract without raw API.
- [x] Verify red.

---

### lib/features/history/data/model
- [x] Split `history_models.dart` into focused files.
- [x] Add `models.dart` barrel only.
- [x] Add query/export/analytics models where justified.
- [x] Move dummy fallback data under `data/model/dummy/`.

---

### lib/features/history/data/repository
- [x] Add provider history/analytics endpoint constants.
- [x] Wire `HistoryRepo` / `HistoryRepoImpl` to `ApiClient`.
- [x] Keep repo input model-free and output `ApiResult<Response>`.

---

### lib/features/history/domain/service
- [x] Parse history and recent order envelopes.
- [x] Parse performance, revenue analytics, ratings analytics, and export responses.
- [x] Compose the existing `HistoryData` aggregate from the separate endpoints.
- [x] Return dummy fallback only on API failure, not on successful empty lists.

---

### lib/features/history/presentation
- [x] Update `HistoryController` to own loading state, history data, export CSV, and selected status.
- [x] Keep existing P-08 widgets behavior stable.
- [x] Keep UI form primitives out of the controller.

---

### Documentation + Verification
- [x] Update provider API checklist.
- [x] Update docs/API notes, registry, decisions, learning log, and handoff.
- [x] Format changed Dart files.
- [x] Run analyze and full tests.
