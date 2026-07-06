# Provider Foundation Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Create a runnable, rebranded Sylvia Bond Provider Flutter foundation from the GitHub Sylvia-Bond app with provider dummy UI as the first screen target.

**Architecture:** Keep the existing GetX and feature-folder structure. Retain shared foundations, remove customer feature wiring, and introduce provider-only dummy state without backend calls.

**Tech Stack:** Flutter 3.44.0 through FVM, GetX, ScreenUtil, shared_preferences, http, app-local JSON translations.

---

### Task 1: Source Copy And Workspace Safety

**Files:**
- Preserve: `Gift shop/`
- Copy: GitHub `Dcodaxproducts/Sylvia-Bond` branch `development`

- [x] Copy GitHub source into the provider workspace.
- [x] Confirm `Gift shop/` design references remain in place.
- [x] Confirm workspace is now a git checkout on `development`.

### Task 2: Rebrand App Identity

**Files:**
- Modify: `pubspec.yaml`
- Modify: `.env`
- Modify: `ios/Flutter/Environment.xcconfig`
- Modify: `lib/core/utils/app_constants.dart`
- Modify: Dart imports under `lib/`
- Modify: Android package/namespace files as needed.

- [x] Rename Dart package from `startup_repo` to `sylvia_bond_provider`.
- [x] Replace package imports from `package:startup_repo/` to `package:sylvia_bond_provider/`.
- [x] Set visible app name to `Sylvia Bond Provider`.
- [x] Set Android bundle id to `com.dcodax.sylvia_bond_provider`.
- [x] Set iOS bundle id to `com.dcodax.sylviaBondProvider`.

### Task 3: Provider App Surface

**Files:**
- Modify: `lib/core/helper/get_di.dart`
- Modify: `lib/core/helper/navigation.dart`
- Modify: `lib/features/splash/presentation/view/splash_screen.dart`
- Create: `lib/features/provider_dashboard/...`
- Modify: `assets/languages/en.json`
- Modify: `assets/languages/ar.json`

- [x] Keep only theme, language, splash, auth, and provider dashboard bindings in initial dependency setup.
- [x] Route authenticated users to provider dashboard.
- [x] Build provider dashboard shell with local dummy module cards for dashboard, items, offers, assigned orders, update status, history, ratings/chat, payout, and settings.
- [x] Add translation keys used by the new provider shell.

### Task 4: Prune Customer Feature Wiring

**Files:**
- Remove or disconnect: customer feature imports and bindings no longer used by the provider shell.

- [x] Remove unused feature binding imports from `get_di.dart`.
- [x] Remove navigation defaults that point to customer dashboard screens.
- [x] Delete unused customer feature folders only when retained code no longer imports them.

### Task 5: Verification

**Files:**
- All changed Dart and config files.

- [x] Run `dart format --page-width 110` on changed Dart files.
- [x] Run `fvm flutter analyze`.
- [x] Attempt a local Flutter tooling sanity check after analyzer passes.
- [x] Record any environment blockers in the final status.
