# Checklist: auth-session-retention

> **Status:** 5/5 files done
> **Pattern:** persisted auth token controls splash routing
> **Correct pattern:** auth state stored in `SharedKeys.token`/`SharedKeys.refreshToken`; splash should route authenticated users to dashboard

---

### ~~lib/features/splash/data/repository/splash_repo.dart~~ ✅
- [x] Add stored auth session checks

---

### ~~lib/features/splash/data/repository/splash_repo_impl.dart~~ ✅
- [x] Read persisted token and refresh token from `SharedPreferences`

---

### ~~lib/features/splash/domain/service/splash_service.dart + splash_service_impl.dart~~ ✅
- [x] Expose stored auth state to presentation

---

### ~~lib/features/splash/presentation/controller/splash_controller.dart~~ ✅
- [x] Add startup route decision

---

### ~~lib/features/splash/presentation/view/splash_screen.dart~~ ✅
- [x] Route to dashboard when auth exists instead of always login
