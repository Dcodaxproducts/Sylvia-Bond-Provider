# Checklist: items-layer-scaffold

> **Status:** 5/5 tasks done
> **Pattern:** Add complete Items `data/domain/presentation` layer scaffold even while backend is absent.
> **Correct pattern:** `ItemsBinding` registers repo, service, and controller; controller depends on service; service owns dummy data access for now.

---

### Task 1: Red test
- [x] Add Items architecture test for repository/service/binding/controller layer files.
- [x] Verify current implementation fails because repo/service files are missing.

---

### Task 2: Layer scaffold
- [x] Add empty/no-backend `ItemsRepo` and `ItemsRepoImpl`.
- [x] Add `ItemsService` and `ItemsServiceImpl`.
- [x] Wire `ItemsBinding` as repo → service → controller.
- [x] Inject `ItemsService` into `ItemsController`.

---

### Task 3: Verification
- [x] Format changed Dart/test files.
- [x] Analyze changed Dart/test files.
- [x] Run Items/Dashboard/Auth tests.
- [x] Run full analyze/test/build.

---

### Task 4: Project memory
- [x] Update registry/decisions/learning log.
- [x] Write handoff note.

---

### Task 5: Graph/checks
- [x] Run `git diff --check`.
- [x] Run `code-review-graph build`.
