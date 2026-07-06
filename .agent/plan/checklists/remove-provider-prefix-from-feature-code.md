# Checklist: remove-provider-prefix-from-feature-code

> **Status:** 4/4 tasks done
> **Pattern:** This is already the provider app, so feature folders/files/classes should not repeat `provider_`/`Provider`.
> **Correct pattern:** Use `dashboard`, `home`, `items`, `orders`, `offers`, `settings` feature names and matching app-local class names.

---

### ~~Task 1: Rename feature folders and files~~ ✅
- [x] `provider_dashboard` -> `dashboard`.
- [x] `provider_home` -> `home`.
- [x] `provider_items` -> `items`.
- [x] `provider_orders` -> `orders`.
- [x] `provider_offers` -> `offers`.
- [x] `provider_settings` -> `settings`.

---

### ~~Task 2: Rename Dart symbols and imports~~ ✅
- [x] Replace app-local `ProviderDashboard*` symbols with `Dashboard*`.
- [x] Replace app-local `ProviderHome*` symbols with `Home*`.
- [x] Replace placeholder tab screen symbols with `ItemsScreen`, `OrdersScreen`, `OffersScreen`, `SettingsScreen`.
- [x] Update core navigation, DI, splash, and tests.

---

### ~~Task 3: Verification~~ ✅
- [x] `fvm dart format --page-width 110` changed Dart/test files.
- [x] `fvm dart analyze` changed Dart/test files.
- [x] `fvm flutter test test/features/dashboard/dashboard_screen_test.dart`.
- [x] `fvm flutter test test/features/auth/provider_auth_flow_test.dart`.
- [x] `fvm flutter analyze`.
- [x] `fvm flutter build apk --debug`.

---

### ~~Task 4: Notes~~ ✅
- [x] Update registry/decisions/learning log.
- [x] Write handoff.
