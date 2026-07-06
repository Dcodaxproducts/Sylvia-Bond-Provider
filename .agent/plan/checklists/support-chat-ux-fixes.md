# Checklist: support-chat-ux-fixes

> **Status:** 4/4 fixes done
> **Pattern:** slow chat APIs need explicit pending state and support threads must hydrate messages
> **Correct pattern:** ChatController owns chat pending/message state; Support screen reads ChatController state; widgets show loading from controller state

---

### ~~lib/features/chat/presentation/controller/chat_controller.dart~~ ✅
- [x] Add support-thread starting state and expose it for Contact Support.
- [x] Add per-thread sending state and return success from `sendMessage`.
- [x] Hydrate thread messages after support thread creation.
- [x] Force messages sent by this provider to render as provider-owned.

---

### ~~lib/features/support/presentation/widgets/contact/support_option_card.dart~~ ✅
- [x] Add disabled/loading visual state for slow Support option actions.

---

### ~~lib/features/support/presentation/view/contact_support_screen.dart~~ ✅
- [x] Bind Live Chat option loading state to `ChatController.isStartingSupportChat`.

---

### ~~lib/features/chat/presentation/widgets/chat_composer.dart~~ ✅
- [x] Bind send button loading/disabled state to `ChatController.isSendingMessage(thread.id)`.
