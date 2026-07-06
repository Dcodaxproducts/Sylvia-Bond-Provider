# Checklist: orders-p06-dropdown-typography-polish

> **Status:** 3/3 files/groups done
> **Pattern:** P-06 dropdown must own its field/menu surfaces and P-06 text should stay medium/regular
> **Correct pattern:** `dropdownColor: context.theme.cardColor`, light field fill, and reduced weights from `w600/w700` to `w500/w600`

---

### ~~test/features/orders/orders_screen_test.dart~~ ✅
- [x] Assert fulfillment dropdown field background.
- [x] Assert source includes explicit dropdown menu color.
- [x] Assert representative P-06 detail text weights are lighter.

---

### ~~lib/features/orders/presentation/widgets/details/~~ ✅
- [x] Add explicit dropdown menu color and light field fill in `OrderFulfillmentCard`.
- [x] Lower summary, timeline, item, amount, and total weights to match P-06 more closely.

---

### ~~lib/features/orders/presentation/widgets/notifications/ and order_status_badge.dart~~ ✅
- [x] Lower notification title/section and status badge weights.
