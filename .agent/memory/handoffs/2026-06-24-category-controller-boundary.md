# Handoff: Category Controller Boundary

## Context

Provider signup needs business categories from `GET /api/v1/provider-business-categories/lookup`.
Auth previously owned the category repo/service parsing path and selected category state, which violated the project layer rule after user clarification.

## Decision

Categories now own category lookup through:

- `features/categories/data/repository/CategoryRepo`
- `features/categories/domain/service/CategoryService`
- `features/categories/presentation/controller/CategoryController`

Auth signup presentation composes with `CategoryController`, but auth data/domain/controller/mixin layers do not own category lookup or state.

## Changed

- Moved business category models/repo/service/controller into `features/categories`.
- Registered `CategoryBinding` before `AuthBinding`.
- Updated `RegisterScreen` and `SignupCategoryDropdown` to use `CategoryController`.
- Removed category lookup methods/state from `AuthService`, `AuthServiceImpl`, `AuthController`, and auth test fakes.
- Added architecture coverage preventing auth data/domain/controller/mixin category ownership.

## Verification

- `fvm flutter test test/features/categories/category_api_integration_test.dart test/features/auth/auth_architecture_test.dart test/features/auth/provider_auth_flow_test.dart`
- `fvm flutter analyze` -> no issues found.
- `fvm flutter test` -> 103 tests passed.
- `code-review-graph build` -> 99 files, 508 nodes, 2063 edges.
