# Checklist: offers-p04-ui

> **Status:** 5/5 steps done
> **Pattern:** dummy-data-first provider feature matching `Gift shop/P-04_ Create & Manage Offers.png`
> **Correct pattern:** complete `data/domain/presentation` scaffold, dashboard tab body only, Create Offer as pushed route, app wrappers for controls

---

### ~~test/features/offers/offers_screen_test.dart~~ ✅
- [x] Add red tests for architecture scaffold, route separation, app wrapper usage, offers list UI, and create offer form behavior.

---

### ~~lib/features/offers/data + domain + controller~~ ✅
- [x] Add offer status enum, dummy models, empty repo, dummy service, binding, and `OffersController`; register binding in `get_di.dart`.

---

### ~~lib/features/offers/presentation/widgets/list~~ ✅
- [x] Build promotional offers list with create CTA, active/scheduled sections, status pills, thumbnail cards, and manage/edit actions.

---

### ~~lib/features/offers/presentation/view/create_offer_screen.dart + widgets/form~~ ✅
- [x] Build pushed Create Offer route with item selection, discount details, duration fields, eligibility rules, activation switch, and publish action.

---

### ~~assets/languages + docs~~ ✅
- [x] Add required translations, update registry/decisions/learning/handoff, and run verification.

---

## Verification

- [x] `fvm flutter analyze`
- [x] `fvm flutter test test/features/offers/offers_screen_test.dart`
- [x] `fvm flutter test`
- [x] `fvm flutter build apk --debug`
- [x] `git diff --check`
- [x] `code-review-graph build`

Warnings observed so far:
- Flutter still prints the iOS CocoaPods/Swift Package Manager migration warning.
- Android debug build still prints the Kotlin Gradle Plugin future-compatibility warning.
