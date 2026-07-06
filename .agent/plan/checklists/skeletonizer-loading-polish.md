# Checklist: skeletonizer-loading-polish

> **Status:** 5/5 files done
> **Problem:** First-load gates exist, but shared skeletons still use the older `shimmer` wrapper with weak theme colors.
> **Correct pattern:** Keep public skeleton widgets stable, power them with `skeletonizer`, keep fallback data out of first paint, and verify with tests/analyzer.

---

### ~~pubspec.yaml / pubspec.lock~~ ✅
- [x] Add `skeletonizer:^2.1.3`.
- [x] Remove `shimmer` after all direct imports are gone.

---

### ~~test/core/widgets/shimmer_test.dart~~ ✅
- [x] Add red widget test proving `ScreenInitialShimmer` renders through `Skeletonizer`.
- [x] Add red widget test proving `CustomShimmer` wraps image placeholders with `Skeletonizer`.

---

### ~~lib/core/widgets/shimmer.dart~~ ✅
- [x] Replace `package:shimmer` usage with `skeletonizer`.
- [x] Keep `CustomShimmer`, `SkeletonBox`, `SkeletonCircle`, `SkeletonLine`, `SkeletonListTile`, `InitialLoadingSkeleton`, and `ScreenInitialShimmer` public APIs stable.
- [x] Use theme-aware config/effects instead of flat card/text alpha colors.

---

### ~~lib/core/widgets/app_image.dart~~ ✅
- [x] Replace direct grey placeholder color with theme-aware skeleton placeholder.

---

### ~~Docs / Verification~~ ✅
- [x] Update registry, decisions, learning log, and handoff.
- [x] Run `fvm dart format --page-width 110` on changed Dart files.
- [x] Run focused tests.
- [x] Run `fvm flutter analyze`.
- [x] Run full `fvm flutter test`.
- [x] Run `code-review-graph build`.
