# Handoff: Chat List Support Dedupe UI

## Context

- User reported that each Live Chat click had created a new row in the Customer Chat list.
- Previous support-chat fix prevents new duplicate creation, but existing backend duplicates still appear in `GET /api/v1/chats`.
- The chat-list card also needed to match the reference: outlined row with avatar, online dot, title/subtitle, and chevron.

## Changes

- Added a regression test in `test/features/support/support_screen_test.dart`.
- `ChatController.loadThreads()` now normalizes loaded threads and collapses duplicate support chats.
- Support-thread selection is shared between list normalization and Live Chat open.
- `ChatThreadTile` now renders a chat-list row without message preview/shadow, with avatar/status dot keys and lighter typography.

## Verification

- `fvm flutter test test/features/support/support_screen_test.dart --plain-name "chat list collapses duplicate support threads to the real support conversation"` passed.
- `fvm flutter test test/features/support/support_screen_test.dart` passed.

## Next Suggested Manual Check

- Open Customer Chat on the approved provider account.
- Expected: one Support Chat row even if backend still has old duplicate support threads.
- Tap Support Chat.
- Expected: opens the thread with prior provider messages where available.
