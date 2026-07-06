# Checklist: enhanced-enum-metadata

> **Status:** 8/8 files done
> **Pattern:** feature enum metadata should live in enhanced-enum constructor fields.
> **Correct pattern:** enum values carry `labelKey`, `apiValue`, `foregroundColor`, `backgroundColor`, and icons as final fields. Keep parsing helpers only for dynamic backend values.

---

### Analysis
- [x] Read `.agent/brain/BRAIN.md`.
- [x] Read `.agent/skills/flutter/SKILL.md`.
- [x] Read `.agent/skills/flutter/architecture.md`.
- [x] Read `.agent/memory/decisions.md`.
- [x] Discovered feature enum files under `lib/features/*/data/enum/`.

---

### ~~test/features/enum_metadata_architecture_test.dart~~ ✅
- [x] Add architecture test rejecting `switch (this)` in feature enum metadata files.
- [x] Verify red.

---

### ~~lib/features/auth/data/enum/otp_flow.dart~~ ✅
- [x] Replace title/subtitle switch getters with constructor fields.

---

### ~~lib/features/items/data/enum/item_availability.dart~~ ✅
- [x] Replace label/color/isActive switch getters with constructor fields.

---

### ~~lib/features/offers/data/enum/offer_discount_type.dart~~ ✅
- [x] Replace label/api switch getters with constructor fields.

---

### ~~lib/features/offers/data/enum/offer_status.dart~~ ✅
- [x] Replace label/api/color switch getters with constructor fields.

---

### ~~lib/features/orders/data/enum/assigned_order_status.dart~~ ✅
- [x] Replace label/color switch getters with constructor fields.

---

### ~~lib/features/history/data/enum/history_order_status.dart~~ ✅
- [x] Replace label/color switch getters with constructor fields.

---

### ~~lib/features/payouts/data/enum/payout_status.dart~~ ✅
- [x] Replace status/method label/color/icon switch getters with constructor fields.

---

### ~~lib/features/ratings/data/enum/review_status.dart~~ ✅
- [x] Replace label/badge/color switch getters with constructor fields.

---

### Documentation + Verification
- [x] Update architecture skill stable enum guidance.
- [x] Log decision and learning.
- [x] Write handoff.
- [x] Format changed Dart files.
- [x] Run analyze and full tests.
