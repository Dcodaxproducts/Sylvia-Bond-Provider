# Checklist: enum-parsing-boundary

> **Status:** 0/3 files done
> **Pattern:** feature enums store metadata only.
> **Correct pattern:** JSON/backend parsing happens in response models/services using enum fields such as `apiValue`; enums do not expose `fromBackend` / `fromIsActive` helpers.

---

### Analysis
- [x] Read `.agent/brain/BRAIN.md`.
- [x] Read `.agent/skills/flutter/SKILL.md`.
- [x] Read `.agent/skills/flutter/architecture.md`.
- [x] Audited `fromBackend` / `fromIsActive` call sites.

---

### ~~test/features/enum_metadata_architecture_test.dart~~ ✅
- [x] Reject backend parsing helpers inside enum files.
- [x] Verify red.

---

### ~~lib/features/items~~ ✅
- [x] Move availability parsing into `InventoryItemModel.fromJson`.
- [x] Replace `ItemAvailability.fromIsActive` call sites with direct enum choice.

---

### ~~lib/features/offers~~ ✅
- [x] Move offer status parsing into `OfferModel.fromJson`.
- [x] Remove `OfferDiscountType.fromBackend` if unused.

---

### Documentation + Verification
- [x] Update enum architecture guidance.
- [x] Update decision/learning/handoff notes.
- [x] Format changed Dart files.
- [x] Run analyze and full tests.
