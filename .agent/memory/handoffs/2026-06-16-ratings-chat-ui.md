# Handoff: Ratings & Chat UI

## Scope

- Built `features/ratings` as a dummy-data-first provider feature.
- Added Customer Reviews, Respond to Review, and Customer Chat routes from `Gift shop/Ratings/Chat.png`.
- Added Settings support row: Ratings & Chat.

## Architecture

- Controller owns plain state:
  - selected review filter
  - local public replies
  - local sent chat messages
- Form primitives stay in widgets:
  - `ReviewResponseForm`
  - `ChatComposer`
- Repo/service/binding are present even without backend.

## Verification

Run before handoff:

```bash
dart format --page-width 110 <changed dart files>
jq empty assets/languages/en.json assets/languages/ar.json
fvm flutter analyze
fvm flutter test test/features/ratings/ratings_chat_screen_test.dart
fvm flutter test
code-review-graph build
```
