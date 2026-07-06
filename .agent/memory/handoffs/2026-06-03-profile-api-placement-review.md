# Handoff: profile/address/user API placement review

## Scope
- Reviewed current app screens and existing repo/service/controller boundaries for Swagger profile, address, and user-related APIs.
- No app implementation changes made.

## Placement Notes
- `GET /api/v1/auth/me` already exists as `Endpoints.authMe` and `AuthRepo.me()`/`AuthService.me()`.
- `PATCH /api/v1/auth/me` should be added to the existing auth repo/service only if kept as auth ownership, but UI state should live in a new `features/profile` controller because profile screens are currently presentation-only.
- `ProfileScreen`, `ProfileHeader`, `ProfileAvatar`, `EditProfileScreen`, and `PersonalInfoScreen` are direct consumers for own-profile data/update.
- `DELETE /api/v1/auth/account` already has a UI hook in `UserSettingScreen` delete-account dialog and should be wired through existing auth repo/service/controller.
- Customer address endpoints should live under a new `features/profile/data/domain/presentation` boundary or a focused account/address feature; do not confuse them with `features/contacts`, whose address field is recipient/contact metadata.
- Direct customer address consumers:
  - `DashboardHeader` displays default address.
  - `PersonalInfoScreen` displays address currently hardcoded.
  - A future address management screen should own list/create/update/delete/default flows.
  - Checkout/gift payment flow can later read selected/default address, but current gift flow has no address selector.
- Customer user-safety endpoints have no current UI. Natural future consumers are contact detail/user profile/message contexts for block/report flows.
- Admin `/api/v1/users*` endpoints do not belong in mobile customer profile screens unless an admin dashboard section is added.

## Existing Relevant Files
- `lib/core/utils/endpoints.dart`
- `lib/features/auth/data/repository/auth_repo.dart`
- `lib/features/auth/data/repository/auth_repo_impl.dart`
- `lib/features/auth/domain/service/auth_service.dart`
- `lib/features/auth/domain/service/auth_service_impl.dart`
- `lib/features/auth/presentation/controller/auth_controller.dart`
- `lib/features/profile/presentation/view/profile.dart`
- `lib/features/profile/presentation/view/edit_profile.dart`
- `lib/features/profile/presentation/view/personal_info.dart`
- `lib/features/profile/presentation/view/user_setting.dart`
- `lib/core/widgets/dashboard_header.dart`
