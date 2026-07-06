# Checklist: category-controller-boundary

> **Status:** Complete
> **Correct pattern:** Signup UI may read `AuthController` and `CategoryController`; auth service/repo must not own category lookup.
> **Reason:** Categories are their own feature layer. Auth owns authentication only.

---

### Tests

- [x] Add failing tests proving category lookup belongs to `features/categories`.
- [x] Add failing tests proving auth service/controller no longer exposes category lookup state.

---

### Category Feature

- [x] Move category models from `features/auth/data/model` to `features/categories/data/model`.
- [x] Move `CategoryRepo` and `CategoryRepoImpl` to `features/categories/data/repository`.
- [x] Add `CategoryService` and `CategoryServiceImpl`.
- [x] Add `CategoryController`.
- [x] Add `CategoryBinding` and register it in `get_di.dart`.

---

### Signup UI

- [x] Update `SignupCategoryDropdown` to use `CategoryController`.
- [x] Update `RegisterScreen` to load/read `CategoryController`.
- [x] Keep `RegisterRequestModel` in auth and pass selected category id from the screen.

---

### Auth Cleanup

- [x] Remove category repo/service imports and constructor params from auth service/binding.
- [x] Remove category state/methods from `AuthController`.
- [x] Remove category models from auth `models.dart`.
- [x] Update test fakes that no longer need category methods.

---

### Docs

- [x] Supersede the previous "Signup Categories Stay In Auth Boundary" decision.
- [x] Update registry/auth flow docs.
- [x] Write handoff.

---

### Verification

- [x] `fvm dart format --page-width 110 ...`
- [x] `fvm flutter analyze` — no issues found
- [x] `fvm flutter test` — 103 tests passed
- [x] `code-review-graph build` — 99 files, 508 nodes, 2063 edges
