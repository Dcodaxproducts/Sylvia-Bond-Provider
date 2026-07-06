# Handoff: Support Chat Thread Reuse

Date: 2026-07-03 12:19 PKT

## Root Cause

- Live backend creates a new `SUPPORT_CHAT` thread every time `POST /api/v1/chats/threads` is called, even with `createIfMissing=true`.
- The provider's sent message was persisted in the previous thread, while reopening Live Chat opened a newly created thread.
- Live message payloads identify provider messages as `senderType="PARTICIPANT"` / `sender.role="PARTICIPANT"`, not `PROVIDER`.

## Live Evidence

- First support open thread: `cmr4lhi3w001l0n4bomh8himc`.
- Sent message persisted in that thread: `Provider support reopen check 20260703121120`.
- Second support open created a different thread: `cmr4lhtor001s0n4b0s0fbma1`.
- `GET /api/v1/chats?limit=20` returned both support threads, newest first.
- The newest thread only had the default initial message; the older thread contained the real provider message.

## Fixed

- `ChatController.startSupportChat()` now refreshes `GET /api/v1/chats` before creating a thread.
- Existing `SUPPORT_CHAT` / `SUPPORT` threads are reused before creating new ones.
- When multiple support threads exist, the controller prefers one whose last message is not the default initial support message.
- The selected thread is hydrated through `GET /api/v1/chats/threads/{id}/messages` before opening the chat screen.
- `ChatMessageModel` treats live `PARTICIPANT` sender metadata as provider-side for this provider app.

## Verification

- Added regression coverage:
  - `PARTICIPANT` messages render on provider side.
  - Contact Support reuses a support thread that already has real messages and does not call create-thread.
- `fvm flutter test test/features/support/support_screen_test.dart` -> all 9 passed.
- `fvm flutter analyze` -> no issues.
- `fvm flutter test` -> all 181 passed.

## Next

- Re-run on simulator: Contact Support -> Live Chat -> send message -> back/close -> Live Chat again.
- Expected: existing support thread opens and the previous sent message remains visible.
