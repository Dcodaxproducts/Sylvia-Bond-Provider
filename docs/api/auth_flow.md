# Provider Auth Flow

Last updated: 2026-07-03

## Purpose

This document defines how provider auth should behave for a real user and how the app code must map each user action through the architecture layers.

Auth flow must stay one-way:

`Widget/Form -> AuthController -> AuthService -> AuthRepo / SessionRepo -> ApiClient / local persistence`

Widgets own Flutter primitives such as `GlobalKey<FormState>`, `TextEditingController`, `FocusNode`, timers, and local `ValueNotifier`s. Controllers own plain auth state and loading state only. Services own request serialization, response parsing, and use-case decisions. Repositories own data-source access only.

## User States

| State | Meaning | User-facing behavior |
| --- | --- | --- |
| Unknown | App is launching and checking stored auth | Splash stays visible while restore decision runs. |
| Guest/Unauthenticated | No valid token/session | User lands on Login. |
| Authenticated | Stored token is verified by backend or refresh succeeds for a provider session | User lands on Dashboard. |
| Needs Email Verification | Login failed because backend says email is not verified | User is routed to OTP verification. |
| Password Reset Requested | Forgot-password email request succeeded | User is routed to reset OTP entry. |
| Reset OTP Verified | Reset OTP was accepted | User is routed to create-new-password. |
| Authenticated Password Change | User is signed in and changes password from Settings | User stays in Settings flow and gets success/failure feedback. |

## Startup Session Restore

1. App opens Splash.
2. Splash waits for its startup delay.
3. If an access token is stored, call `AuthService.me()` to verify it with the backend.
4. If `/auth/me` returns a provider user, open Dashboard.
5. If access-token verification fails and a refresh token exists, call `AuthService.refreshSession()`.
6. If refresh returns a provider session, persist the new session and open Dashboard.
7. If no token exists, verification fails, refresh fails, or the restored session is not provider-owned, clear local session and open Login.

Edge cases:

- Invalid bearer token / expired access token -> clear local token/user state and route to Login.
- Invalid/expired refresh token -> clear local token/user state and route to Login.
- App killed during splash -> repeat restore on next launch.
- API failure during refresh -> treat as unauthenticated unless backend gives a valid session.

Current verification:

- `SplashController.restoreAuthSession()` checks stored access/refresh state, calls `AuthService.me()` for stored access tokens, and calls `AuthService.refreshSession()` only when needed.
- `SplashScreen` routes to `DashboardScreen` or `LoginScreen` based on restore result.
- `splash_auth_session_test.dart` verifies stored access tokens are not trusted until `me()` succeeds and invalid stored sessions are cleared.

## Invalid Bearer Token During App Use

1. Any authenticated API can return HTTP 401 with `Invalid bearer token` / `UnauthorizedException`.
2. `ApiClientImpl` parses the backend envelope through `ApiErrorParser`.
3. If the response is an invalid-bearer/unauthenticated 401, the global unauthorized handler runs once for the current token.
4. The handler calls `AuthService.clearSession()` so `SessionRepo` removes access token, refresh token, stored user, and API header.
5. The handler routes to `LoginScreen` with previous routes removed.

Edge cases:

- Multiple API calls returning the same invalid token should not stack multiple Login routes.
- A new successful login resets the API-client unauthorized guard because `SessionRepo.saveSession()` updates the header with the new token.
- Wrong-password/login failures should stay on Login and should not be treated as an authenticated-session restore.

Current verification:

- `api_client_impl_test.dart` verifies the exact `Invalid bearer token` 401 payload invokes the unauthorized handler once.
- `SessionRepoImpl.clearSession()` remains the only layer that removes token/user persistence and clears the API header.

## Login

1. User enters email and password.
2. Login form validates email format and minimum password rules before any API call.
3. Sign-in button shows loading and blocks double-submit while `AuthController.isLoading` is true.
4. `AuthController.login(email, password)` calls `AuthService.login`.
5. `AuthService.login` calls `AuthRepo.login` with a serialized map body.
6. On session success:
   - Save access token, refresh token, user, and API header via `SessionRepo`.
   - Persist remembered credentials only if Remember Me is enabled.
   - Navigate to Dashboard.
7. On email-not-verified failure:
   - Store the verification email in controller state.
   - Request a fresh verification code through `POST /api/v1/auth/resend-verification-email`.
   - Navigate to account verification OTP only when the fresh verification request succeeds.
8. On any other failure:
   - Stay on Login.
   - Let `ApiClient` / error parser show the backend error.

Edge cases:

- Empty email/password -> validation message, no API call.
- Invalid email format -> validation message, no API call.
- Password shorter than the app minimum -> validation message, no API call.
- Repeated tap while loading -> ignored by `PrimaryButton`.
- If the backend cannot send a fresh verification code, stay on Login; the OTP screen should not open for an expired or missing code.
- Remember Me off -> credentials are cleared from persistence.
- Remember Me on + login success -> credentials are restored into Login fields next app start.

Current verification:

- `LoginScreen` owns form key/controllers and calls `AuthController.login`.
- `AuthController.login` stores session/email-verification state, requests a fresh verification email for `EMAIL_NOT_VERIFIED`, and persists remembered credentials only after a real session.
- `AuthServiceImpl.login` unwraps `ApiResult<Response>` and returns `LoginResultModel`.
- `SessionRepoImpl` owns token/user persistence and API header update.
- `auth_api_integration_test.dart` verifies login request serialization, nested token envelope parsing, and session persistence.
- `provider_auth_flow_test.dart` verifies successful login opens dashboard.
- `provider_auth_flow_test.dart` verifies unverified login requests a fresh verification email before opening account OTP flow.

## Remember Me

1. User toggles Remember Me on Login.
2. `AuthPreferenceMixin.toggleRememberMe` calls `AuthService.setRememberMe`.
3. `SessionRepoImpl.setRememberMe` stores the flag.
4. On successful login:
   - If enabled, email/password are saved.
   - If disabled, stored email/password are removed.
5. On next Login screen build, `AuthController` reads remembered values through service-backed getters and pre-fills the form.

Edge cases:

- Toggling off must clear previously stored credentials.
- Failed login must not persist credentials.
- Credentials are only a convenience for the local device; real auth remains token/session based.

Current verification:

- `AuthPreferenceMixin` delegates persistence to `AuthService`.
- `SessionRepoImpl` is the only auth layer code that touches `SharedPreferences` for remembered credentials.
- `auth_architecture_test.dart` rejects persistence access in controllers/mixins.

## Provider Signup

1. User opens Signup from Login.
2. Signup is one route with fixed progress/header and a scrollable step body.
3. Step 1 validates account fields: first name, last name, email, contact number, and password.
4. Step 2 validates business fields: business name, API-loaded business category, and business address; tax ID remains optional.
5. Step 3 collects supported fulfillment preferences (`PICKUP` and/or `DELIVERY`).
6. Final Create Account builds `RegisterRequestModel` with the selected category id.
7. `AuthController.register(request)` calls `AuthService.register`.
8. `AuthService.register` serializes the request and calls `AuthRepo.register`.
9. On session success:
   - Persist session through `SessionRepo`.
   - Navigate to Dashboard.
10. On failure or missing session:
   - Stay on Signup.
   - Let backend/API error handling show the issue.

Edge cases:

- User can go back from step 3 -> step 2 and step 2 -> step 1.
- Back from step 1 returns to Login.
- Invalid current step prevents moving forward.
- Fulfillment defaults to delivery-only until user changes it.
- Category lookup failure leaves the dropdown empty, blocks step validation, and prevents sending a placeholder category id.
- If backend changes signup to require email verification instead of returning a session, service/controller should introduce an explicit verification-required result before routing.

Current verification:

- `RegisterScreen` owns `SignupFormState`, validates current step, and calls `AuthController.register` before navigation.
- `CategoryController.loadBusinessCategories()` calls `CategoryService.getBusinessCategories()` for `GET /api/v1/provider-business-categories?lookup=true`.
- `SignupCategoryDropdown` is a real `DropdownButtonFormField` backed by `CategoryController` category state.
- `SignupFormState` owns form keys/controllers/notifiers and builds `RegisterRequestModel` with required `firstName`, `lastName`, and the selected category id.
- The register request does not serialize the removed legacy `name` or `autoAcceptOrders` fields.
- `auth_api_integration_test.dart` verifies provider signup location serializes with Swagger `lat` / `lng` keys.
- `category_api_integration_test.dart` verifies category repo/service/controller behavior.
- `provider_auth_flow_test.dart` verifies signup records a real register request with category id before dashboard navigation.

## Account Email Verification

1. User reaches OTP after an unverified login and successful fresh verification-code request.
2. User enters the latest 6-digit OTP.
3. Verify button calls `AuthController.verifyEmail(otp)`.
4. Controller reads the verification email saved during login/register.
5. If OTP length is not 6, show validation error and do not call service.
6. If verification email is missing, show validation error and do not call service.
7. `AuthService.verifyEmail(email, otp)` calls public `POST /api/v1/auth/verify-reset-otp` with `email` and `otp`.
8. On service success, show success screen and route to Login.
9. Resend calls `AuthController.resendOtp()`, using the verification email saved during login/register.

Edge cases:

- Empty/incomplete OTP -> validation message, no API call.
- Missing verification email during resend -> validation email error.
- Resend is throttled by the local cooldown timer.
- Failed verification -> stay on OTP; backend/API error is shown by API layer.
- `Invalid or expired OTP` after unverified login usually means no fresh verification code was requested or the user entered an older code.
- `POST /api/v1/auth/verify-email` is an authenticated bearer-token endpoint and must not be used after `EMAIL_NOT_VERIFIED` login because that login response has no access token.

Current verification:

- `OtpScreen` calls `AuthController.verifyEmail` for account verification.
- `AuthController.verifyEmail` enforces 6-digit OTP and stored email before service call.
- `AuthServiceImpl.verifyEmail` uses `verifyResetOtp` repo call so account OTP is public email+OTP verification, not bearer verification.
- `provider_auth_flow_test.dart` verifies unverified login goes through account verification and records email+OTP.
- `auth_api_integration_test.dart` verifies account email verification uses the public `verify-reset-otp` body and does not call `verify-email`.

## Forgot Password And Reset Password

1. User taps Forgot Password on Login.
2. Forgot Password screen validates email.
3. Verify button calls `AuthController.forgotPassword(email)`.
4. On success, route to `OtpScreen(flow: passwordReset, email: email)`.
5. User enters 6-digit reset OTP.
6. Verify calls `AuthController.verifyResetOtp(email, otp)`.
7. On success, route to `ResetScreen(email, otp)`.
8. User enters new password and confirmation.
9. Reset screen validates password and confirmation match.
10. Submit calls `AuthController.resetPassword(ResetPasswordRequestModel)`.
11. On success, route to password-changed success screen, then Login.

Edge cases:

- Invalid email -> stay on Forgot Password.
- Failed email request -> stay on Forgot Password.
- Incomplete OTP -> stay on OTP.
- Resend reset OTP uses the email passed into the reset OTP route.
- App killed mid-reset loses constructor route data; user should restart Forgot Password.
- New password mismatch -> stay on Reset Password, no API call.
- Backend reset failure -> stay on Reset Password and show API error.

Current verification:

- `ForgetScreen` owns email form state and calls `AuthController.forgotPassword`.
- `OtpScreen` verifies reset OTP before pushing Reset.
- `ResetScreen` owns password form state and calls `AuthController.resetPassword`.
- `provider_auth_flow_test.dart` verifies forgot/reset records forgot email, reset OTP, and reset password request.

## Authenticated Change Password

1. Authenticated user opens Settings -> Change Password.
2. User enters old password, new password, and confirmation.
3. Form validates old password presence, new password minimum, and confirmation match.
4. Submit calls `AuthController.changePassword(currentPassword, newPassword)`.
5. On success, show a success toast.
6. On failure, stay on screen and let API error handling show the issue.

Edge cases:

- Empty old password -> validation message.
- Weak new password -> validation message.
- Confirmation mismatch -> validation message.
- Failed backend response -> no local success state.
- Forgot Password link opens the unauthenticated reset flow.

Current verification:

- `ChangePasswordForm` owns its controllers/form key and calls `AuthController.changePassword`.
- `settings_screen_test.dart` verifies Change Password records old/new password through auth service.

## Logout

1. Authenticated user taps Logout in Settings.
2. Logout button calls `AuthController.logout()`.
3. Controller calls `AuthService.logout()`.
4. Service calls `AuthRepo.logout()`.
5. On success:
   - Service clears local session through `SessionRepo`.
   - Controller clears in-memory session.
   - Settings routes to Login and removes previous routes.
6. On failure:
   - User remains on Settings.
   - API layer shows error.

Edge cases:

- Logout API failure must not silently clear UI session unless service confirms success.
- After logout, Dashboard should not remain in back stack.

Current verification:

- `SettingsScreen` wraps Logout in `GetBuilder<AuthController>` and routes to Login only after controller success.
- `settings_screen_test.dart` verifies logout calls auth service and returns to Login.

## Social Login

Social login is visible in the design but backend OAuth/provider setup is not integrated yet.

Current expected behavior:

1. User taps Facebook, Google, or Apple social login.
2. App shows an unavailable message.
3. App does not navigate and does not silently fail.

Future behavior:

1. Social provider SDK starts OAuth.
2. App receives provider token.
3. Controller calls a dedicated social-login use case.
4. Service exchanges provider token with backend.
5. Normal session persistence and dashboard routing happen after backend session success.

Current verification:

- `SocialLogin` shows `social_login_unavailable` instead of using no-op handlers.
- `auth_architecture_test.dart` rejects `onPressed: () {}` and `onTap: () {}` inside auth presentation.

## Guest Session

`AuthController.startGuestSession()` and `AuthService.guestSession()` exist, but no active provider UI entry currently starts a guest provider session.

Expected behavior if a guest entry is added:

1. User taps guest/preview entry.
2. Controller requests guest session with optional capabilities.
3. Guest session should not persist auth tokens unless product explicitly requires it.
4. Guest-only screens must block provider actions that require a real account.

Current verification:

- Method exists in controller/service/repo chain.
- No active UI entry means this is not part of the current real-user flow.

## Delete Account / Account Deletion

`AuthController.deleteAccount()` and related repo methods exist, but no active provider route is verified for account deletion/cancel deletion yet.

Expected behavior when added:

1. User must confirm destructive action through a dialog/sheet.
2. Controller calls delete-account use case.
3. On success, local session is cleared and user is routed to Login.
4. On failure, user remains authenticated and sees backend error.

Current verification:

- Controller/service/repo methods exist.
- No active UI path is currently covered; add a route-specific test before exposing this action.

## Cross-Verification Summary

| Flow | Code status | Automated verification |
| --- | --- | --- |
| Startup restore | Implemented | Source verified in `SplashController` / `SplashScreen`; no dedicated widget test yet. |
| Login success | Implemented | `provider_auth_flow_test.dart` verifies credentials reach service and dashboard opens. |
| Login email-not-verified | Implemented | `provider_auth_flow_test.dart` verifies OTP flow opens and verify call is made. |
| Remember Me | Implemented | `auth_architecture_test.dart` verifies persistence stays out of controller/mixins; source verified in `AuthPreferenceMixin` / `SessionRepoImpl`. |
| Signup | Implemented | `provider_auth_flow_test.dart` verifies `RegisterRequestModel` reaches service before dashboard. |
| Signup categories | Implemented | `category_api_integration_test.dart` verifies lookup endpoint, parsing, controller selection, and signup selected id. |
| Account OTP verify/resend | Implemented | Account verify covered by `provider_auth_flow_test.dart`; resend source verified. |
| Forgot/reset password | Implemented | `provider_auth_flow_test.dart` verifies email request, OTP verify, and reset request. |
| Authenticated change password | Implemented | `settings_screen_test.dart` verifies auth service receives old/new password. |
| Logout | Implemented | `settings_screen_test.dart` verifies auth service logout and Login routing. |
| Session management | Service/controller ready, no active UI | `auth_api_integration_test.dart` verifies session list parsing plus logout-all/delete-session actions. |
| Social login | Explicit unavailable state | `auth_architecture_test.dart` rejects no-op auth handlers. |
| Guest session | Controller/service ready, no UI | Not active; add test before exposing UI. |
| Delete account | Controller/service/repo ready, no UI | Not active; add confirmation route and test before exposing UI. |

## Verification Commands

Run these before changing auth behavior:

```bash
fvm flutter test test/features/auth/auth_architecture_test.dart
fvm flutter test test/features/auth/provider_auth_flow_test.dart
fvm flutter test test/features/settings/settings_screen_test.dart
fvm flutter analyze
```

Run full regression before handoff:

```bash
fvm flutter test
```
