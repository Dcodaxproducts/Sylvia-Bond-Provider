# Handoff: Settings Ratings And Chat Split

## Scope

- Completed Provider Production Readiness Task 10A.
- Renamed Settings support tile from `ratings_chat` / `Ratings & Chat` to `ratings` / `Ratings`.
- Added separate Settings `chat` tile.
- Added `ChatThreadsScreen` as the Settings Chat entry route.
- Added `ChatThreadTile` for thread-list rows.
- Updated EN/AR language keys for Ratings, Chat, and chat empty state.
- Updated Settings/Ratings tests to lock the split and reject the old `ratings_chat` route id.

## Behavior

- Settings `Ratings` opens `CustomerReviewsScreen`.
- Settings `Chat` opens `ChatThreadsScreen`.
- `ChatThreadsScreen` reads `ChatController.threads`, shows shimmer while initially loading, shows empty state when threads are empty, and opens `CustomerChatScreen(threadId: thread.id)` for the selected thread.
- Settings no longer opens a hardcoded chat thread.

## Verification

- Red check before implementation:
  - `fvm flutter test test/features/settings/settings_screen_test.dart` failed because support ids were still `ratings_chat`.
  - `fvm flutter test test/features/ratings/ratings_chat_screen_test.dart` failed because `chat_threads_screen.dart` did not exist.
- Green checks after implementation:
  - `fvm flutter test test/features/settings/settings_screen_test.dart test/features/ratings/ratings_chat_screen_test.dart` — passed `14/14`.
  - `fvm flutter analyze` — no issues found.

## Next

- Active plan now points to Task 11: History Analytics and Refunds.
- Before coding Task 11, re-audit current `history` UI because Performance Analytics still mixes recent orders, ratings summary, status filters, no-op controls, and read-only save copy.
