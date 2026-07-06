# Architectural Decisions

> Log every significant technical choice here. Format: date, decision, rationale.
> AI reads this before making architectural choices. Human reviews periodically.

<!-- Example:
## 2026-03-18 — Use FlutterSecureStorage for auth tokens
**Context:** Needed persistent secure storage for JWT tokens.
**Decision:** FlutterSecureStorage over SharedPreferences.
**Rationale:** SharedPreferences is plaintext. FSS uses Keychain (iOS) and EncryptedSharedPreferences (Android).
-->

## 2026-06-24 — Settings API Uses Existing Layer Boundaries
**Context:** Settings needed provider profile and business-info APIs without repeating prior architecture violations.
**Decision:** `SettingsRepo` calls `ApiClient` and returns `ApiResult<Response>` only. `SettingsServiceImpl` serializes request models and parses envelopes. `SettingsController` keeps only plain state/loading flags.
**Rationale:** Matches repo skill rules and keeps `ApiClient`, persistence, and Flutter form primitives out of service/controller layers.

## 2026-06-24 — Provider Business Admin Fields Are Read-Only
**Context:** Business info responses may include approval/status/verification state, but those are backend/admin-controlled.
**Decision:** Parse `approvalStatus`, `status`, and `verificationRequired` when present, but never include them in business-info PATCH request models.
**Rationale:** Prevents provider UI from accidentally mutating admin-owned workflow state.
