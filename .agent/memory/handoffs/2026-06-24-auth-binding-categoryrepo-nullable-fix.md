# Handoff: Auth Binding CategoryRepo Nullable Fix

Date: 2026-06-24

## Bug

iOS launch crashed while resolving `AuthService`:

`"CategoryRepo?" not found. You need to call "Get.put(CategoryRepo?())" or "Get.lazyPut(()=>CategoryRepo?())"`

## Root Cause

`AuthServiceImpl.categoryRepo` is nullable, so `categoryRepo: Get.find()` in `AuthBinding` inferred `Get.find<CategoryRepo?>()`. The binding registered `CategoryRepo`, not `CategoryRepo?`.

## Fix

Changed `AuthBinding` to resolve the dependency with the concrete registered type:

`categoryRepo: Get.find<CategoryRepo>()`

## Regression Test

Added `auth_api_integration_test.dart` coverage that registers the core dependencies, runs `AuthBinding.dependencies()`, and resolves `AuthService`.

## Verification

- Red regression reproduced the launch failure: `"CategoryRepo?" not found`.
- `fvm flutter test test/features/auth/auth_api_integration_test.dart --plain-name "binding resolves auth service with category repo dependency"` passed after the fix.
- `fvm flutter analyze` -> no issues.
- `fvm flutter test` -> 102 tests passed.
- `code-review-graph build` -> 99 files, 512 nodes, 2081 edges.
