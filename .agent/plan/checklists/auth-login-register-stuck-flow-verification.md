# Checklist: auth-login-register-stuck-flow-verification

> **Status:** 4/4 done
> **Pattern:** login/register/OTP flows must stay recoverable and public auth APIs must not send stale bearer headers
> **Correct pattern:** public auth endpoints omit `Authorization`; failed OTP/register attempts reset loading and keep user on an editable route

---

### ~~test/core/api/api_client_impl_test.dart~~ ✅
- [x] Add RED test for public auth endpoints omitting stale bearer headers.
- [x] Add guard that protected/provider endpoints still send bearer when a token exists.

---

### ~~test/features/auth/provider_auth_flow_test.dart~~ ✅
- [x] Add OTP failure recoverability test.
- [x] Add register failure recoverability test.

---

### ~~lib/core/api/api_client_impl.dart~~ ✅
- [x] Remove `Authorization` from public auth requests, including when old prefs contain a stale token.

---

### ~~verification~~ ✅
- [x] Format changed Dart files.
- [x] Run core API test.
- [x] Run auth feature tests.
- [x] Run analyzer.
- [x] Run full tests.
- [x] Run `git diff --check`.
