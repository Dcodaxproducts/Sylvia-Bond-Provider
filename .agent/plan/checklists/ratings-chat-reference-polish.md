# Checklist: ratings-chat-reference-polish

> **Status:** 5/5 done
> **Pattern:** Reference-matched UI polish for `Gift shop/Ratings/Chat.png` without backend integration.
> **Correct pattern:** Test the visual contract first, then tighten widgets using existing app wrappers/tokens.

---

### ~~test/features/ratings/ratings_chat_screen_test.dart~~ ✅
- [x] Add failing expectations for no review status chips, floating bottom nav context, inline reply composer, corrected response CTA, package photo asset, and chat composer controls.

---

### ~~lib/features/ratings/data + assets~~ ✅
- [x] Add local visual asset paths to dummy models and register rating/chat assets without introducing backend logic.

---

### ~~lib/features/ratings/presentation/widgets/reviews~~ ✅
- [x] Match the Reviews screen reference: compact cards, purple stars, filter text only, inline reply composer, no horizontal status chip row.

---

### ~~lib/features/ratings/presentation/widgets/chat~~ ✅
- [x] Match the Chat reference: image bubble uses local package photo, composer has exact icon/text/send/chip structure, and message widths stay stable.

---

### ~~verification/docs~~ ✅
- [x] Format changed Dart, run focused test red/green, full analyze/test, diff check, CRG update, and handoff/learning notes.
