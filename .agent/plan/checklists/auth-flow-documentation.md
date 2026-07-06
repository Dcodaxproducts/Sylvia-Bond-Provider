# Checklist: auth-flow-documentation

> **Status:** 5/5 areas done
> **Pattern:** document real auth behavior, verify current code against it, and fix small mismatches found during verification.
> **Correct pattern:** auth flows call `AuthController -> AuthService -> AuthRepo`; route/form widgets own Flutter primitives; docs include user behavior, edge cases, and code verification status.

---

### Discovery
- [x] Reload brain, Flutter skill, architecture rules, registry, and auth decisions.
- [x] Search existing docs and auth/settings/splash code paths.

---

### Change Password Gap
- [x] Add failing settings test proving Change Password calls auth service.
- [x] Wire `ChangePasswordForm` through `AuthController.changePassword`.
- [x] Verify settings/auth tests after the fix.

---

### Flow Document
- [x] Create auth flow document under `docs/api/`.
- [x] Include startup restore, login, remember me, signup, email verification, forgot/reset, change password, logout/delete/future cases, edge cases, and UX behavior.
- [x] Add a cross-verification matrix with code/test evidence.

---

### Agent Docs
- [x] Update registry/decisions/learning log/handoff.

---

### Verification
- [x] `dart format --page-width 110` on changed Dart files.
- [x] `jq empty assets/languages/en.json assets/languages/ar.json`.
- [x] `fvm flutter test test/features/settings/settings_screen_test.dart`.
- [x] `fvm flutter test test/features/auth/auth_architecture_test.dart`.
- [x] `fvm flutter test test/features/auth/provider_auth_flow_test.dart`.
- [x] `fvm flutter test test/features/ratings/ratings_chat_screen_test.dart --plain-name "settings ratings chat row opens reviews route"`.
- [x] `fvm flutter analyze`.
- [x] `fvm flutter test`.
