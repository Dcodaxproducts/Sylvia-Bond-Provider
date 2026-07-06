# Handoff: Ratings Chat And History Performance Plan Research

## Scope

- Updated Provider Production Readiness plan with the user-requested Ratings/Chat and History/Performance concerns.
- Added Task 10A for Settings Ratings and Chat tile split.
- Expanded Task 11 for Order History, Performance Analytics, and Refund Requests.
- Updated active plan and checklist with the new pending slices.
- Added decisions and learning-log entries so future implementation keeps the researched feature boundaries.

## API Research

Confirmed from live Swagger on 2026-07-01:

- Ratings/reviews stay under `/api/v1/provider/reviews...`.
- Chat is a separate module:
  - `GET /api/v1/chats`
  - `GET /api/v1/chats/quick-replies`
  - `POST /api/v1/chats/threads`
  - `GET /api/v1/chats/threads/{threadId}`
  - `GET /api/v1/chats/threads/{threadId}/messages`
  - `POST /api/v1/chats/threads/{threadId}/messages`
  - `PATCH /api/v1/chats/threads/{threadId}/read`
  - `PATCH /api/v1/chats/threads/{threadId}/status`
- History/performance/refunds are separate provider slices:
  - `GET /api/v1/provider/orders/history`
  - `GET /api/v1/provider/orders/export`
  - `GET /api/v1/provider/orders/performance`
  - `GET /api/v1/provider/orders/analytics/revenue`
  - `GET /api/v1/provider/orders/analytics/ratings`
  - `GET /api/v1/provider/orders/recent`
  - `/api/v1/provider/refund-requests...`

## Findings

- Settings still has a combined support tile with `id='ratings_chat'`, `titleKey='provider_ratings_chat'`, routed to `CustomerReviewsScreen`.
- That tile should become Ratings only.
- A separate Chat tile should open a real chat entry route under `features/chat`, not a hardcoded `CustomerChatScreen(threadId: 'chat_john')`.
- Current History/Performance UI mixes order history, recent orders, status tabs, revenue/performance analytics, ratings summary, no-op filter/calendar controls, and read-only save copy.
- Performance should not include ratings/recent-orders/status-tabs unless product confirms those belong there.

## Updated Files

- `docs/superpowers/plans/2026-06-29-provider-production-readiness.md`
- `.agent/plan/checklists/provider-production-readiness.md`
- `.agent/plan/active.md`
- `.agent/memory/decisions.md`
- `.agent/memory/learning_log.md`

## Next

- Implement Task 10A first:
  - Rename Settings `Ratings & Chat` tile to Ratings.
  - Add separate Chat tile.
  - Route Chat to a real chat thread list/entry screen.
- Then implement Task 11:
  - Split Order History and Performance Analytics responsibilities.
  - Remove/relocate suspicious analytics UI.
  - Parallelize reads with partial success.
  - Add Refund Requests feature.
