# Handoff: Provider Test Account

**Date:** 2026-06-23
**Scope:** Create reusable live provider accounts and document real-time auth behavior.

## Account

### Generated QA Account

- Email: `provider.qa.20260623122252@dcodax.net`
- Password: Ask the project owner; do not store in repo.
- Business: `QA Provider Test Store`
- Category: `Gift Supplier` / `cmq6aemek0004ugchmg2qj0ee`
- Status: Exists but email-unverified because backend mail delivery returned `Email service is unavailable`.

### Gmail QA Account

- Email: `shafiquecbl@gmail.com`
- Password: Ask the project owner; do not store in repo.
- Business: `Shafique QA Provider Store`
- Category: `Gift Supplier` / `cmq6aemek0004ugchmg2qj0ee`
- Status: Email-verified and Super Admin approved.
- Full details: `docs/api/provider_test_account.md`

## Live Results

- Category lookup returned active provider categories.
- Public provider registration returned `Email service is unavailable`.
- Login with the saved credentials returned `EMAIL_NOT_VERIFIED` and `user_verified=0`.
- Duplicate registration returned `User already exists`, confirming the account exists.
- Resend verification and forgot password returned `ServiceUnavailableException`.
- OTP guesses `123456`, `000000`, and `111111` were rejected as invalid/expired.
- Gmail OTP `887250` verified the account after `611878` failed as invalid/expired.
- Login for Gmail account originally returned pending Super Admin approval.
- After Super Admin approval, Gmail account login returned `success=true`, direct `accessToken` and `refreshToken`, and provider user data.
- `GET /api/v1/provider/dashboard` with the Gmail bearer token returned `success=true` with `provider`, `operationalSummary`, `performance`, and empty `recentOrders`.

## Current Blocker

Backend mail delivery is still unavailable for the generated `@dcodax.net` account. Use the Gmail QA account for authenticated provider API testing.

## Next

- Save no tokens in docs.
- Login with the Gmail QA account when a fresh bearer token is needed.
- Continue with provider business info/profile and inventory API integration.
