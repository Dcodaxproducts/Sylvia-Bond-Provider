# Provider Sign Up Wizard UI Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build the provider `P-01 Sign up` 3-step wizard from the local `Gift shop/P-01_ Sign up.png` reference.

**Architecture:** Keep the existing `auth` feature. Reuse `AuthScreenShell`, app design tokens, GetX controller fields where useful, and local `ValueNotifier` state for the wizard step and fulfillment selection. No provider backend wiring in this pass; final create account routes locally to the provider dashboard.

**Tech Stack:** Flutter, GetX, ScreenUtil, app design tokens, local JSON translations, widget tests.

---

### Task 1: Red Test

**Files:**
- Modify: `test/features/auth/provider_auth_flow_test.dart`

- [x] Add a widget test that pumps `RegisterScreen`, expects step 1 provider account copy, taps through step 2 and step 3, and verifies create account routes to the dashboard.
- [x] Run `fvm flutter test test/features/auth/provider_auth_flow_test.dart`.
- [x] Expected: fail because the current register screen is still the old customer-style form.

### Task 2: Signup Widgets

**Files:**
- Create: `lib/features/auth/presentation/widget/provider_signup_progress.dart`
- Create: `lib/features/auth/presentation/widget/provider_signup_info_card.dart`
- Create: `lib/features/auth/presentation/widget/provider_fulfillment_option_card.dart`

- [x] Add class-based widgets for step progress, the business-details info card, and fulfillment selection cards.
- [x] Use app tokens, context typography, `.tr`, and theme-aware colors.

### Task 3: Register Wizard

**Files:**
- Modify: `lib/features/auth/presentation/view/register.dart`
- Modify: `assets/languages/en.json`
- Modify: `assets/languages/ar.json`

- [x] Replace the old register scroll view with the provider 3-step wizard.
- [x] Step 1: account info fields and continue button.
- [x] Step 2: business details fields, info card, and continue button.
- [x] Step 3: fulfillment options, automatic acceptance switch, and create-account button.
- [x] Keep all actions local: continue changes wizard step, create account calls `AppNav.goToHomePage()`.

### Task 4: Verification

**Files:**
- All changed files.

- [x] Run `fvm dart format --page-width 110` on changed Dart files.
- [x] Run `fvm flutter test test/features/auth/provider_auth_flow_test.dart`.
- [x] Run `fvm flutter test test/features/provider_dashboard/provider_dashboard_screen_test.dart`.
- [x] Run `fvm flutter analyze`.
