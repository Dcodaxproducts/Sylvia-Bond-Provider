# Checklist: auth-api-integration-phase-1

> **Status:** 5/5 areas done
> **Pattern:** wire auth API behavior against live Swagger while preserving `Controller -> Service -> Repository -> ApiClient / SessionRepo`.
> **Correct pattern:** repository methods accept serialized maps/primitives and return `ApiResult<Response>`; services parse envelopes and persist sessions; widgets/controllers never handle raw responses.

---

### Discovery
- [x] Reload brain, Flutter skill, architecture rules, auth decisions, API research, and auth flow document.
- [x] Refresh live Swagger from `https://gift.dcodax.net/docs-json`.
- [x] Confirm auth endpoints and DTO fields for provider login/register/refresh/logout/password flows.
- [x] Probe live guest-session and invalid-login responses for current response envelope.

---

### Parser TDD
- [x] Add failing parser tests for top-level and nested list-shaped backend validation messages.
- [x] Update `ApiErrorParser` with a focused helper for string/list message values.
- [x] Verify parser tests pass.

---

### Auth Model/API TDD
- [x] Add failing auth model/service tests for Swagger-shaped provider register location serialization and session envelope parsing.
- [x] Fix `LocationRequestModel` serialization to use backend `lat`/`lng`.
- [x] Make session parsing robust for direct token fields and nested token/user shapes where needed.
- [x] Verify auth model/service tests pass.

---

### Docs
- [x] Update `docs/api/provider_api_research.md` with the refreshed auth findings.
- [x] Update `.agent` registry/decisions/learning/handoff.

---

### Verification
- [x] `dart format --page-width 110` on changed Dart files.
- [x] `fvm flutter test test/core/api/api_error_parser_test.dart`.
- [x] `fvm flutter test test/features/auth/auth_api_integration_test.dart`.
- [x] `fvm flutter test test/features/auth/auth_architecture_test.dart`.
- [x] `fvm flutter test test/features/auth/provider_auth_flow_test.dart`.
- [x] `fvm flutter analyze`.
- [x] `fvm flutter test`.
- [x] `git diff --check`.
