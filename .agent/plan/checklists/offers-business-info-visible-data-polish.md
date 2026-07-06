# Checklist: offers-business-info-visible-data-polish

> **Status:** 8/8 files done
> **Pattern:** backend status visibility and Business Info disabled-field polish
> **Correct pattern:** render all backend offer statuses; keep disabled inputs neutral and border-clean

---

### ~~test/features/offers/offers_screen_test.dart~~ ✅
- [x] Add regression coverage that `PENDING` backend offers appear on the Offers screen.

---

### ~~test/features/business_info/business_info_screen_test.dart~~ ✅
- [x] Add regression coverage for no inner disabled border on closed-day time fields.

---

### ~~lib/features/offers/data/enum/offer_status.dart~~ ✅
- [x] Store offer section title keys on enum values.

---

### ~~lib/features/offers/presentation/controller/offers_controller.dart~~ ✅
- [x] Expose pending, inactive, expired, and rejected offers as grouped lists.

---

### ~~lib/features/offers/presentation/widgets/list/offers_list_view.dart~~ ✅
- [x] Render non-empty status groups beyond active/scheduled so real pending API data is visible.

---

### ~~lib/features/business_info/presentation/widgets/business/business_info_form.dart~~ ✅
- [x] Add spacing between Tax/EIN and Business Category fields.

---

### ~~lib/core/theme/src/input_decoration_theme.dart~~ ✅
- [x] Make disabled input borders use theme divider color instead of primary.

---

### ~~lib/core/widgets/textfield.dart~~ ✅
- [x] Remove the missing disabled inner border from labeled `CustomTextField`.
