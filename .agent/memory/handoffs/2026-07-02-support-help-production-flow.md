# Handoff: Support Help Production Flow

Date: 2026-07-02 10:51 PKT

## Completed

- Moved Help Center / Contact Support behavior out of Settings into a new `support` feature with data, domain, binding, controller, screens, and widgets.
- Removed the old Settings-owned local Contact Us form and its fake `message_sent` success toast.
- Wired Settings Help Center to `HelpCenterScreen` and Contact Support to `ContactSupportScreen`.
- Added `ChatController.startSupportChat()` backed by `POST /api/v1/chats/threads` using a focused `CreateChatThreadRequestModel`.
- Support behavior decision: static Help Center, external phone/email launch, and API-backed `SUPPORT_CHAT` live chat. No support attachment UI yet, so upload URLs are not applicable.
- Added EN/AR translation keys for support subtitles, help topics, support chat header, and support errors.
- Updated Settings/support tests and registry/decision log.

## Verification

- `fvm flutter analyze` → no issues.
- `fvm flutter test test/features/support/support_screen_test.dart test/features/settings/settings_screen_test.dart test/features/settings/settings_api_integration_test.dart` → all 15 passed.

## Next

- Continue the remaining Production Sweep checklist: no-op handlers, dummy-only screens/actions, tab/filter consistency, and any design/API gaps still pending.
