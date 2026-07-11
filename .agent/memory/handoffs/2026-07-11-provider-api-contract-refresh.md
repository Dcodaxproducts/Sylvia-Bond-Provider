# Handoff: Provider API Contract Refresh

**Started:** 2026-07-09
**Completed:** 2026-07-11
**Status:** Complete. 8/8 phases done.

## Completed

- Migrated provider business category lookup to `/provider-business-categories?lookup=true`.
- Migrated item gift category lookup to `/gift-categories?lookup=true`.
- Updated provider registration to required `firstName` and `lastName` fields.
- Removed legacy register `name` and unsupported `autoAcceptOrders` serialization/UI.
- Restricted Business Info PATCH and UI to current Swagger-supported fields.
- Added full provider Documents data/domain/controller architecture.
- Added provider document selection for PDF, DOC, DOCX, JPG, JPEG, and PNG.
- Preserved existing image picker behavior for profile and item media.
- Added Documents screen, shimmer, empty/retry state, status cards, submit, and re-upload UI.
- Added lazy Settings route; Settings itself makes no Documents API calls.
- Merged definitions and submissions so unsubmitted requirements remain visible after the first upload.
- Updated auth, items, settings, uploads, category-contract, and provider-documents API docs.
- Added a copy-ready backend request for provider gift-category lookup access.
- Fixed the Settings payout navigation test to center destinations after the new Documents row increased list height.
- No dummy data was added.

## Verification

- All 32 changed Dart files formatted with page width 110; zero formatter changes remained.
- `fvm flutter analyze` - no issues.
- `fvm flutter test` - passed, 199 tests.
- `git diff --check` - passed.
- `code-review-graph update --brief` - graph updated successfully.
- Live Swagger rechecked on 2026-07-11.

## Live Verification

- Provider business categories returned HTTP 200 and populate signup.
- Provider document definitions and provider submissions returned HTTP 200 with two records each.
- Document POST/PATCH were not live-mutated because they alter the approved QA provider account.
- Access and refresh tokens were not written to the repository.

## External Backend Blocker

- Current Swagger allows `GET /api/v1/gift-categories?lookup=true` only for `SUPER_ADMIN` or `ADMIN` with `giftCategories.read`.
- Approved provider access previously returned HTTP 403.
- Swagger exposes no provider-safe gift-category lookup route.
- Add/Edit Item cannot obtain a valid gift `categoryId` until backend grants provider lookup access or adds a provider endpoint.
- Provider business category IDs must not be substituted for gift category IDs.

## Unrelated Worktree Change

- `ios/Runner.xcodeproj/project.pbxproj` was already modified outside this task and was not changed or reverted.
