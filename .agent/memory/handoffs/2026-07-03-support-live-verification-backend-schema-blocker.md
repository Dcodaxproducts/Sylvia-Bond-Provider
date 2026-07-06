# Handoff: Support Live Verification Backend Schema Blocker

## Context

- User asked to continue after support/chat UI and thread reuse fixes.
- Master production checklist only has Support live verification open.
- Support live verification requires a fresh provider bearer token.

## Live API Result

- Checked at 2026-07-03 17:20 PKT against `https://gift.dcodax.net/`.
- `POST /api/v1/auth/login` was tested for:
  - `provider.qa.20260623122252@dcodax.net`
  - `shafiquecbl@gmail.com`
- Both returned `success=false`, `error.code="InternalServerError"`, and no access token.
- The backend error text references Prisma failing because database column `users.is_verified` does not exist.

## Outcome

- Support/chat live verification remains blocked by backend auth/schema state.
- No app code change was needed in this pass.
- Updated:
  - `.agent/plan/checklists/provider-production-readiness.md`
  - `.agent/plan/active.md`
  - `docs/api/provider_test_account.md`

## Next Action

- Backend needs to restore/migrate the missing `users.is_verified` column or update the auth query.
- After login returns a bearer token, rerun Support live verification:
  - load chat list,
  - open Live Chat,
  - send a message,
  - close/reopen,
  - verify the same support thread and previous message appear.
