# Handoff: auth-session-repo-boundary

## Status

Complete.

## What changed

- Added `SessionRepo` and `SessionRepoImpl` under `lib/features/auth/data/repository/`.
- Moved auth token/user persistence, refresh-token lookup, remember-me storage, and `ApiClient.updateHeader` calls into `SessionRepoImpl`.
- Rewired `AuthServiceImpl` to depend only on `AuthRepo` and `SessionRepo`.
- Removed `ApiClient`, `SharedPreferences`, `SharedKeys`, and `updateHeader` usage from auth service files.
- Removed direct prefs access from `AuthController` and `AuthPreferenceMixin`.
- Rewired `AuthBinding`: API repo gets `ApiClient`, session repo gets `SharedPreferences`/`ApiClient`, service gets repo abstractions, controller gets service.
- Extended `test/features/auth/auth_architecture_test.dart` to guard service/controller/mixin boundaries.
- Updated `AGENTS.md` and `.agent/skills/flutter/architecture.md` with the strict rule.

## Verify

- `fvm flutter test test/features/auth/auth_architecture_test.dart`
- `fvm flutter test test/features/auth/provider_auth_flow_test.dart`
- `fvm flutter analyze`
