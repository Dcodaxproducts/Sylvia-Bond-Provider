# Provider Foundation Design

## Goal

Create a runnable Sylvia Bond Provider Flutter app from the GitHub `Dcodaxproducts/Sylvia-Bond` `development` branch, using the existing design system and shared widgets as the base while building provider screens from local dummy data.

## Scope

- Copy the GitHub source app into this workspace and preserve the supplied `Gift shop/` design reference PNGs.
- Rebrand Dart package identity, visible app labels, Android/iOS environment identity, and core app constants to Sylvia Bond Provider.
- Keep shared foundations that are useful for the provider app: core API/client helpers, theme, language, auth, splash, common widgets, assets, and translations.
- Replace the customer-facing first-run surface with a provider dashboard shell that links to the provider screen set represented by the PNG references.
- Keep backend integration dormant for now. Provider screens use local dummy models/controllers and do not call provider APIs.

## Architecture

The app keeps the source repo's Flutter/GetX feature structure: `data`, `domain`, and `presentation` where a feature needs state. The foundation pass introduces a focused `provider_dashboard` feature for the post-login hub and leaves the detailed provider screens for the next screen-by-screen implementation passes. Navigation uses the existing `AppNav` helper and provider route entries use constructors rather than `Get.arguments`.

## Retained Feature Set

- `core`
- `auth`
- `language`
- `theme`
- `splash`
- provider dashboard shell

Customer marketplace, contacts, calendar, favorites, gifts, payments, orders, premium, rewards, subscriptions, transactions, and wallet are removed from dependency injection and navigation for this first provider prototype. Their files may be removed when no retained import depends on them.

## Verification

- Run `dart format --page-width 110` on changed Dart files.
- Run `fvm flutter analyze` if FVM has Flutter 3.44.0 available.
- If analyzer is clean, attempt a lightweight run/build sanity command to confirm the project boots far enough for Flutter tooling.
