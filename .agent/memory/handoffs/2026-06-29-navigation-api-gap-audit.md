# Handoff: navigation/API gap audit

Date: 2026-06-29

## Scope

Checked current provider app navigation and visible controls against live Swagger APIs.

## Main Output

- `docs/api/navigation_api_gap_audit.md`

## Key Findings

- Settings `profile` currently opens `UserSettingsScreen`, but that screen is now notification preferences.
- Correct mapping should be:
  - `profile` -> new `EditProfileScreen` backed by `GET/PATCH /api/v1/auth/me`.
  - `email` or renamed notification preferences item -> `UserSettingsScreen`.
- Home bell is no-op even though notifications list/summary/read/action APIs exist.
- Orders bell opens a local dummy notification screen; it should use the shared notifications API, likely filtered with `type=ORDER`.
- `help_center` falls through default with no route. Swagger has no help CMS endpoint, but chat supports `SUPPORT_CHAT`.
- Orders, History, Ratings, Payouts, Items, and Offers still have visible no-op/local-only controls documented in the audit.

## Recommended Next Step

Implement the small Settings navigation fix first:

1. Add `EditProfileScreen`.
2. Route `profile` to `EditProfileScreen`.
3. Route `email`/notifications item to `UserSettingsScreen`.
4. Keep avatar upload disabled until shared upload/media is built.
