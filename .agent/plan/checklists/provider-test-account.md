# Checklist: provider-test-account

> **Status:** 4/4 areas done
> **Pattern:** create a reusable live QA provider and document real-time API behavior.
> **Correct pattern:** use public provider registration, live category lookup, no saved tokens, and document backend blockers honestly.

---

### Discovery
- [x] Read brain and Flutter skill.
- [x] Search docs for existing provider test credentials.
- [x] Fetch live provider business categories.

---

### Live Account
- [x] Register QA provider with category `Gift Supplier`.
- [x] Verify login behavior with saved email/password.
- [x] Confirm duplicate registration returns `User already exists`.
- [x] Check resend verification, forgot password, OTP, and provider dashboard behavior.

---

### Docs
- [x] Create `docs/api/provider_test_account.md`.
- [x] Link test account status from `docs/api/provider_api_research.md`.
- [x] Record the mail-service blocker and no-token rule.

---

### Verification
- [x] Live API calls completed against `https://gift.dcodax.net/`.
- [x] Account exists but remains unverified because email service is unavailable.
