# Provider Auth Sign In UI Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build the provider `P-01 Sign In` UI flow from the local `Gift shop/P-01_ Sign In.png` reference.

**Architecture:** Keep the existing `auth` feature and GetX controller wiring. Add small class-based auth widgets under `lib/features/auth/presentation/widget/`, keep screens as orchestration, and keep backend calls dormant by routing locally for the prototype flow.

**Tech Stack:** Flutter, GetX, ScreenUtil, Pinput, app design tokens, local JSON translations.

---

### Task 1: Red Tests

**Files:**
- Create: `test/features/auth/provider_auth_flow_test.dart`

- [x] Add widget tests that verify the provider sign-in reference copy renders and that forgot password moves through OTP, reset, and success.
- [x] Run `fvm flutter test test/features/auth/provider_auth_flow_test.dart`.
- [x] Expected: fail because the current forgot flow jumps directly to reset and provider-specific auth copy/widgets are not implemented.

### Task 2: Shared Auth Widgets

**Files:**
- Create: `lib/features/auth/presentation/widget/auth_screen_shell.dart`
- Create: `lib/features/auth/presentation/widget/auth_header.dart`
- Create: `lib/features/auth/presentation/widget/auth_back_button.dart`
- Modify: `lib/features/auth/presentation/widget/logo_widget.dart`

- [x] Add class-based shared widgets for the reference screen spacing, centered logo, and back button.
- [x] Keep spacing/radius/typography tied to app tokens and context extensions.

### Task 3: Sign In Screen

**Files:**
- Modify: `lib/features/auth/presentation/view/login.dart`
- Modify: `assets/languages/en.json`
- Modify: `assets/languages/ar.json`

- [x] Rebuild sign-in using the shared auth shell.
- [x] Match reference copy: welcome heading, provider subtitle, email/password fields, remember-me row, forgot link, primary sign-in button, social divider, and bottom sign-up link.
- [x] Keep submit local: tapping Sign in navigates to `ProviderDashboardScreen` through `AppNav.goToHomePage()`.

### Task 4: Forgot, OTP, Reset, Success

**Files:**
- Modify: `lib/features/auth/presentation/view/forget_screen.dart`
- Modify: `lib/features/auth/presentation/view/otp.dart`
- Modify: `lib/features/auth/presentation/view/reset_screen.dart`
- Modify: `lib/features/auth/presentation/view/success_screen.dart`
- Modify: `assets/languages/en.json`
- Modify: `assets/languages/ar.json`

- [x] Route `ForgetScreen` verify action to `OtpScreen`.
- [x] Make `OtpScreen` render the reference OTP copy and route locally to `ResetScreen`.
- [x] Make `ResetScreen` render the reference create-password fields and route locally to `SuccessScreen`.
- [x] Make `SuccessScreen` match the password-changed reference and route back to login.

### Task 5: Verification

**Files:**
- All changed files.

- [x] Run `fvm dart format --page-width 110` on changed Dart files.
- [x] Run `fvm flutter test test/features/auth/provider_auth_flow_test.dart`.
- [x] Run `fvm flutter test test/features/provider_dashboard/provider_dashboard_screen_test.dart`.
- [x] Run `fvm flutter analyze`.
- [x] Run `fvm flutter build apk --debug`.
