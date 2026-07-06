# Handoff: profile/address API implementation

## Completed
- Added customer address endpoint constants.
- Added profile feature API stack:
  - `ProfileModel`, `UpdateProfileRequestModel`, `CustomerAddressModel`, `CustomerAddressRequestModel`
  - `ProfileRepo` / `ProfileRepoImpl`
  - `ProfileService` / `ProfileServiceImpl`
  - `ProfileController`
  - `ProfileBinding`
- Registered `ProfileBinding()` in global DI.
- Wired UI consumers:
  - `DashboardHeader` shows profile avatar/default address.
  - `ProfileHeader` and `ProfileAvatar` use loaded profile data.
  - `EditProfileScreen` submits `PATCH /api/v1/auth/me`.
  - `PersonalInfoScreen` shows API-backed phone/email/default address.
  - `UserSettingScreen` delete-account action calls backend and returns to login.
- Added auth delete-account flow through auth repo/service/controller.
- Added toast translation keys: `profile_updated`, `account_deleted`.

## Verification
- `jq empty assets/languages/en.json assets/languages/ar.json` passed.
- `fvm dart format --page-width 110 ...` passed.
- `fvm dart analyze` passed with no issues.
- No `test/` directory exists, so no test suite was run.

## Notes
- Customer address management screens were not created yet. The controller/service/repo methods are ready for list/create/update/delete/default when UI is added.
- Admin `/api/v1/users*` and customer user-safety endpoints are not wired because no current mobile UI consumes them.
