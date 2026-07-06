# Checklist: items-inventory-lookup-detail-delete

> **Status:** 5/5 files done
> **Pattern:** Finish safe provider inventory API reads/delete without wiring unsupported create.
> **Correct pattern:** `ItemsController -> ItemsService -> ItemsRepo -> ApiClient`; repo accepts ids/maps only and returns `ApiResult<Response>`.

---

### Analysis
- [x] Read `.agent/brain/BRAIN.md`.
- [x] Read `.agent/skills/flutter/SKILL.md`.
- [x] Read `.agent/skills/flutter/architecture.md`.
- [x] Read `.agent/memory/decisions.md`.
- [x] Refreshed Swagger inventory schemas from `https://gift.dcodax.net/docs-json`.
- [x] Confirmed create DTO still has no stock field.

---

### ~~test/features/items/items_api_integration_test.dart~~ ✅
- [x] Add failing tests for inventory lookup, detail, and delete endpoint usage.
- [x] Add failing service/controller tests for lookup parsing, detail parsing, and local delete state update.
- [x] Verify red with targeted test.

---

### ~~lib/features/items/data/repository/~~ ✅
- [x] Add API-only repo methods for lookup, detail, and delete.
- [x] Keep repo input primitive-only and output `ApiResult<Response>`.

---

### ~~lib/features/items/domain/service/ + presentation/controller~~ ✅
- [x] Add plain service methods for lookup/detail/delete.
- [x] Add controller state/methods for lookup, selected detail, and delete.
- [x] Keep create flow untouched.

---

### ~~Verification + Docs~~ ✅
- [x] Format changed Dart files.
- [x] Run analyze and Items/dashboard regressions.
- [x] Update provider API checklist, registry, decisions/learning if needed, and handoff.
