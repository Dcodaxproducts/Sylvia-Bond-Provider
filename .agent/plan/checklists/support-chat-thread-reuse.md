# Checklist: support-chat-thread-reuse

> **Status:** 3/3 fixes done
> **Pattern:** Support Live Chat must reuse existing backend thread and parse live sender metadata
> **Correct pattern:** load support threads before create, prefer latest support thread with non-initial messages, parse `PARTICIPANT` as provider-side sender in provider app

---

### ~~lib/features/chat/data/model/chat_message_model.dart~~ ✅
- [x] Treat live API `senderType` / `sender.role` value `PARTICIPANT` as provider-side message.

---

### ~~lib/features/chat/data/model/chat_thread_model.dart~~ ✅
- [x] Store thread metadata: `threadType`, `sourceType`, `lastMessagePreview`, `lastMessageAt`.
- [x] Expose support-thread and real-message helpers for controller selection.

---

### ~~lib/features/chat/presentation/controller/chat_controller.dart~~ ✅
- [x] Refresh thread list before opening support chat.
- [x] Reuse existing support thread before creating a new one.
- [x] Prefer a support thread whose last message is not the default initial support message.
