# Checklist: offers-filter-tabs

> **Status:** 6/6 files done
> **Pattern:** Inventory-style horizontal status tabs for Offers
> **Correct pattern:** `ChoiceChip` tabs, `GetBuilder<OffersController>`, enum metadata, controller-owned selected filter

---

### ~~test/features/offers/offers_screen_test.dart~~ ✅
- [x] Add failing widget coverage for Offers filter tabs and pending filtering.

---

### ~~lib/features/offers/data/enum/offer_filter.dart~~ ✅
- [x] Add enum-backed tab metadata for All and each backend offer status.

---

### ~~lib/features/offers/presentation/controller/offers_controller.dart~~ ✅
- [x] Add selected offer filter state and filtered offers by status.

---

### ~~lib/features/offers/presentation/widgets/list/offers_filter_tabs.dart~~ ✅
- [x] Add Inventory-style horizontal `ChoiceChip` tabs.

---

### ~~lib/features/offers/presentation/widgets/list/offers_list_view.dart~~ ✅
- [x] Render filter tabs and sections from filtered offers.

---

### ~~test/features/enum_metadata_architecture_test.dart~~ ✅
- [x] Include the new offer filter enum in metadata guard coverage.
