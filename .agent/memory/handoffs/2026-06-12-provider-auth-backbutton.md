# Handoff — 2026-06-12 Provider Auth Back Button

## Done

- Added the shared `AuthBackButton` to `ForgetScreen`.
- Tightened `AuthBackButton` to a fixed 36sp outlined frame with shrink-wrap tap target.
- Updated `AuthScreenShell` so screens with a leading control use 16sp left padding instead of the wider 24sp page inset.
- Added widget coverage for forgot-password back-button presence, width, and leading alignment.

## Verification

- `fvm flutter test test/features/auth/provider_auth_flow_test.dart` passed.
- `fvm flutter analyze` passed with no issues.
- Both commands emitted Flutter's CocoaPods/SPM migration warning after pods were installed; it is a warning, not a test/analyzer failure.

## Note

- Auth reference screens still use the custom auth shell instead of `AppBar` to preserve the full-height mockup layout.
