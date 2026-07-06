# Checklist: unused-image-assets-cleanup

> **Status:** 4/4 done
> **Pattern:** remove bundled dummy image folders once production UI has neutral/API-backed fallbacks
> **Correct pattern:** API image URLs when available; initials/placeholders when not; no `assets/images/orders/` or `assets/images/ratings/`

---

### ~~test/production/no_dummy_data_contract_test.dart~~ ✅
- [x] Add contract guard for removed dummy image folders and references.

---

### ~~lib + test references~~ ✅
- [x] Remove order and rating image constants/usages from models, widgets, and fixtures.

---

### ~~pubspec.yaml + assets/images~~ ✅
- [x] Remove dummy folders from asset bundle declarations and filesystem.

---

### ~~verification~~ ✅
- [x] Format changed Dart files.
- [x] Run focused production contract test.
- [x] Run affected feature tests.
- [x] Run analyzer.
- [x] Run full test suite.
- [x] Run `git diff --check`.
