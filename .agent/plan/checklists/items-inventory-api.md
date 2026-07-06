# Checklist: items-inventory-api

> **Status:** 6/6 files done
> **Pattern:** Wire provider inventory list/stats/status update without violating model/service/repo boundaries.
> **Correct pattern:** `ItemsController -> ItemsService -> ItemsRepo -> ApiClient`; repo accepts maps/primitives only; `models.dart` is a barrel only.

---

### Analysis
- [x] Read `.agent/brain/BRAIN.md`.
- [x] Read `.agent/skills/flutter/SKILL.md`.
- [x] Read `.agent/skills/flutter/architecture.md`.
- [x] Confirmed Swagger inventory endpoints:
  - `GET/POST /api/v1/provider/inventory`
  - `GET /api/v1/provider/inventory/stats`
  - `GET /api/v1/provider/inventory/lookup`
  - `GET/PATCH/DELETE /api/v1/provider/inventory/{id}`
- [x] Live approved account returns empty inventory, zero stats, and empty inventory lookup.
- [x] Confirmed Add Item stock mismatch: create DTO has no `stock` field.

---

### ~~test/features/items/items_architecture_test.dart~~ ✅
- [x] Add failing test that rejects `item_models.dart` and requires focused model files plus `models.dart` barrel.
- [x] Verify red with `fvm flutter test test/features/items/items_architecture_test.dart`.

---

### ~~test/features/items/items_api_integration_test.dart~~ ✅
- [x] Add failing repo/service/controller tests for inventory list, stats, and availability PATCH.
- [x] Verify red with `fvm flutter test test/features/items/items_api_integration_test.dart`.

---

### ~~lib/features/items/data/model/~~ ✅
- [x] Split `item_models.dart` into focused files.
- [x] Add `InventoryQueryModel`, `InventoryStatsModel`, `InventoryListModel`, and `InventoryItemModel`.
- [x] Move dummy fallback data to `data/model/dummy/items_data.dart`.
- [x] Keep `models.dart` as a barrel only.

---

### ~~lib/features/items/data/repository + domain/service~~ ✅
- [x] Update `ItemsRepo` / `ItemsRepoImpl` to call provider inventory endpoints through `ApiClient`.
- [x] Update `ItemsService` / `ItemsServiceImpl` to parse envelopes and return plain models/lists.
- [x] Keep repo input model-free.

---

### ~~lib/features/items/presentation~~ ✅
- [x] Update `ItemsController` to own loading state, stats, loaded items, local filters, and availability update.
- [x] Update item widgets to use item IDs and optional network images.
- [x] Keep `AddItemScreen` local-only until category + stock API mismatch is resolved.

---

### ~~Verification + Docs~~ ✅
- [x] Format changed Dart files.
- [x] Run analyze and targeted items/dashboard regressions.
- [x] Update registry, decisions, learning log, and handoff.
