# Checklist: orders-p05-process-no-shadow

> **Status:** 1/1 files done
> **Pattern:** P-05 Process action must be flat like the reference
> **Correct pattern:** `PrimaryButton` keeps fixed size and pill shape, with `elevation: 0` and transparent shadow

---

### ~~lib/features/orders/presentation/widgets/assigned_order_card.dart~~ ✅
- [x] L102: `elevation: WidgetStatePropertyAll(8)` -> `WidgetStatePropertyAll(0)`
- [x] L103: purple shadow color -> `Colors.transparent`

---

### ~~test/features/orders/orders_screen_test.dart~~ ✅
- [x] Assert Process button resolves to zero elevation.
- [x] Assert Process button resolves to transparent shadow color.
