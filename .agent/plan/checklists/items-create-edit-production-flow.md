# Checklist: items-create-edit-production-flow

> **Status:** 7/7 steps done
> **Pattern:** backend-backed inventory create/edit with gift categories and uploaded image URLs
> **Correct pattern:** widget form state -> `ItemsController` -> `ItemsService` -> `ItemsRepo` -> `ApiClient`

---

### ~~API Contract~~ ✅
- [x] Confirm Swagger DTO shape for create/update inventory and gift category lookup.
- [x] Use `giftCategoriesLookup` for inventory category ids.
- [x] Do not serialize unsupported stock fields.

---

### ~~Tests First~~ ✅
- [x] Add failing API/service/controller tests for create/update/category lookup.
- [x] Add failing widget/source tests for UploadPicker media, category picker, edit route, and no dummy stock/media controls.
- [x] Run focused item tests and confirm red.

---

### ~~Production Code~~ ✅
- [x] Add focused request/category model files and model barrel exports.
- [x] Add repo/service/controller create/update/category lookup methods without layer leaks.
- [x] Replace Add Item local-only submit with API-backed create.
- [x] Add Edit Item screen using detail/update/delete paths.
- [x] Wire inventory item tap to Edit Item.

---

### Verification
- [x] Run `dart format --page-width 110` on changed Dart files.
- [x] Run focused Items tests.
- [x] Run `fvm flutter analyze`.
- [x] Run `code-review-graph build`.
- [x] Update docs/decisions/handoff.
