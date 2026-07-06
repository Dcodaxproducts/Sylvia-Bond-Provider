# Checklist: invalid-token-session-guard

> **Status:** 8/8 files done
> **Problem:** Cached invalid access tokens route to Dashboard on startup, and authenticated API 401 responses only show a toast.
> **Correct pattern:** Startup validates stored access token through `AuthService.me()`. Global API 401 invalid-bearer handling clears session through `AuthService.clearSession()` and routes to `LoginScreen`.

---

### ~~test/core/api/api_client_impl_test.dart~~ ✅
- [x] Add red test proving `Invalid bearer token` 401 invokes unauthorized handler once.

---

### ~~test/features/splash/splash_auth_session_test.dart~~ ✅
- [x] Add red tests proving startup validates stored access token with `me()`.
- [x] Add red test proving invalid stored access token clears session and returns logged-out.

---

### ~~lib/core/api/api_client_impl.dart~~ ✅
- [x] Add testable client/connectivity injection.
- [x] Add guarded unauthorized handler for 401 invalid bearer / unauthenticated responses.

---

### ~~lib/core/helper/get_di.dart~~ ✅
- [x] Register unauthorized handler after auth binding so it clears session and navigates to `LoginScreen`.

---

### ~~lib/features/auth/domain/service/auth_service.dart / auth_service_impl.dart~~ ✅
- [x] Expose `clearSession()` on the service abstraction for forced local logout.

---

### ~~lib/features/splash/presentation/controller/splash_controller.dart~~ ✅
- [x] Replace cached-token trust with live token verification through `authService.me()`.
- [x] Clear invalid local session when verification/refresh fails.

---

### ~~docs / memory~~ ✅
- [x] Update auth flow docs, registry/decisions/learning log, and handoff.

---

### ~~verification~~ ✅
- [x] Run focused red tests before implementation.
- [x] Run format, focused tests, full tests/analyze, and code-review graph after implementation.
