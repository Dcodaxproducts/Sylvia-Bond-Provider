# Checklist: initial-loading-shimmer

> **Status:** Complete
> **Root cause:** API-backed controllers seed visible state with design dummy data, then start async loading.
> **Correct pattern:** first load shows skeleton; loaded data shows real API state; API failure may fall back only after first load completes.

---

### Tests

- [x] Add red Home controller test for `hasLoaded` / `isInitialLoading`.
- [x] Add red Home widget test proving first paint shows shimmer, not dummy business name.
- [x] Add/update feature controller tests for first-load state where existing API tests already cover loading.

---

### Controller State

- [x] Add `hasLoaded` and `isInitialLoading` to Home, Items, Offers, Orders, History, Settings, Payouts, and Ratings controllers.
- [x] Set `hasLoaded = true` only after the initial load future finishes.
- [x] Keep refresh behavior showing existing loaded data instead of replacing it with full-screen skeleton.

---

### Shimmer UI

- [x] Add/reuse skeleton widgets with `SkeletonBox`, `SkeletonLine`, and `SkeletonListTile`.
- [x] Gate Home first load with a Home skeleton.
- [x] Gate Items, Offers, Orders, History, Settings, Payouts, and Ratings first load with skeletons.

---

### Docs

- [x] Log decision: dummy fallback is post-failure only, not first paint.
- [x] Update registry/handoff.

---

### Verification

- [x] `fvm dart format --page-width 110 ...`
- [x] `fvm flutter analyze` — no issues found
- [x] `fvm flutter test` — 104 tests passed
- [x] `code-review-graph build` — 99 files, 512 nodes, 2095 edges
