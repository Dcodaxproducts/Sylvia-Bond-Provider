# Checklist: chat-list-support-dedupe-ui

> **Status:** 4/4 files done
> **Pattern:** backend can return multiple support chat threads; chat list should show one reusable support conversation using the design list-tile style
> **Correct pattern:** ChatController normalizes loaded threads; ChatThreadTile renders outlined chat-list rows with avatar/status/title/subtitle/chevron only

---

### ~~test/features/support/support_screen_test.dart~~ ✅
- [x] Add regression test that duplicate support threads collapse to one visible list row and keep the real-message thread.

---

### ~~lib/features/chat/presentation/controller/chat_controller.dart~~ ✅
- [x] Normalize loaded threads so historical duplicate support chats render once.
- [x] Reuse the same support-thread preference helper for list normalization and live-chat open.

---

### ~~lib/features/chat/presentation/widgets/chat_thread_tile.dart~~ ✅
- [x] Rework tile to match the chat-list reference: outlined card, larger avatar/status dot, lighter text, no message-preview row.

---

### ~~.agent/memory/*~~ ✅
- [x] Log the thread-list dedupe decision and handoff.
