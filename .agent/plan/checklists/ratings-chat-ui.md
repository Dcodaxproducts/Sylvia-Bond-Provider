# Checklist: ratings-chat-ui

> **Status:** 5/5 done
> **Pattern:** Dummy-data-first route feature with `data/domain/presentation`, Settings support entry, and practical reply/message controls.
> **Reference:** `Gift shop/Ratings/Chat.png`

---

### ~~test/features/ratings/ratings_chat_screen_test.dart~~ ✅
- [x] Add red tests for architecture scaffold, controller dummy state, Customer Reviews route, Respond route, Chat route, and Settings navigation.

---

### ~~lib/features/ratings/data + domain + controller~~ ✅
- [x] Add review status enum, ratings/chat models, empty repo, service, binding, and `RatingsController` without Flutter UI primitives.

---

### ~~lib/features/ratings/presentation/widgets + view~~ ✅
- [x] Add summary, review cards, reply form, chat bubbles, composer widgets, then assemble `CustomerReviewsScreen`, `RespondToReviewScreen`, and `CustomerChatScreen`.

---

### ~~lib/features/settings + DI + translations~~ ✅
- [x] Register `RatingsBinding`, add Settings support row, wire it with `AppNav.push`, and add missing EN/AR keys.

---

### ~~docs/verification~~ ✅
- [x] Add `docs/api/ratings_api.md`, update registry/decisions/learning/handoff, then run format/analyze/tests/CRG.
