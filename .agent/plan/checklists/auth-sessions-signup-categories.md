# Checklist: auth-sessions-signup-categories

> **Status:** Complete
> **Correct pattern:** `Controller -> Service -> Repository -> ApiClient`
> **Repo rule:** primitive/map input only, `ApiResult<Response>` output only

---

### Core Prep

- [x] Mark Phase 2 complete because parser tests/code and endpoint constants already exist.

---

### Auth Sessions

- [x] Add tests for provider-role login guard and session management methods.
- [x] Add focused auth session list model file.
- [x] Expose `sessions`, `logoutAllSessions`, and `deleteSession` through `AuthService`/`AuthController`.

---

### Signup Categories

- [x] Add tests for provider business category lookup repo/service/controller flow.
- [x] Add focused provider category model/query files.
- [x] Wire signup category dropdown to controller-owned category state.

---

### Documentation

- [x] Update provider API checklist and auth flow docs.
- [x] Write handoff.

---

### Verification

- [x] `fvm dart format --page-width 110 ...`
- [x] `fvm flutter analyze`
- [x] `fvm flutter test`
- [x] `code-review-graph build`
