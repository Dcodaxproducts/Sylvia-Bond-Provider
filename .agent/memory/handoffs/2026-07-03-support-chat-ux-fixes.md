# Handoff: Support Chat UX Fixes

Date: 2026-07-03 11:51 PKT

## Fixed

- Live Chat option now shows a loading spinner while `POST /api/v1/chats/threads` and message hydration are pending.
- Chat send button now shows a loading spinner and disables repeat taps while the send-message API is pending.
- Messages sent by the provider render on the provider side even if the backend response has an unexpected sender role.
- Opening Support Live Chat now hydrates thread messages through `GET /api/v1/chats/threads/{id}/messages`, so previous support messages can render when the same thread is reopened.
- Contact Support still renders in shallow Settings tests when Chat/API bindings are not available, while the real app path continues to use `ChatController`.

## Files

- `lib/features/chat/data/model/chat_message_model.dart`
- `lib/features/chat/data/model/chat_thread_model.dart`
- `lib/features/chat/presentation/controller/chat_controller.dart`
- `lib/features/chat/presentation/widgets/chat_composer.dart`
- `lib/features/support/presentation/view/contact_support_screen.dart`
- `lib/features/support/presentation/widgets/contact/support_option_card.dart`
- `test/features/support/support_screen_test.dart`
- `.agent/plan/checklists/support-chat-ux-fixes.md`

## Verification

- `fvm flutter test test/features/support/support_screen_test.dart` -> passed.
- `fvm flutter test test/features/support/support_screen_test.dart test/features/settings/settings_screen_test.dart` -> passed.
- `fvm flutter test` -> all 179 passed.
- `fvm flutter analyze` -> no issues.
