# Checklist: dashboard-bottom-nav-inset

> **Status:** 5/5 files done
> **Problem:** Dashboard uses a floating bottom nav with `extendBody`, but tab bodies and FABs use inconsistent local bottom spacing.
> **Correct pattern:** Bottom-nav height, margin, content inset, and FAB inset come from one dashboard-owned metrics helper.

---

### ~~test/features/items/items_screen_test.dart~~ ✅
- [x] Add a widget contract that Inventory FAB is offset above the dashboard bottom nav.

---

### ~~test/features/dashboard/dashboard_screen_test.dart~~ ✅
- [x] Update bottom nav margin assertion to use the shared metrics helper.

---

### ~~lib/features/dashboard/presentation/widgets/navigation/dashboard_bottom_nav.dart~~ ✅
- [x] Extract reusable bottom-nav metrics from the nav widget instead of local margin math.

---

### ~~lib/features/* bottom-nav tab scroll views~~ ✅
- [x] Replace per-tab magic bottom padding with shared dashboard content padding.

---

### ~~lib/features/items/presentation/view/items_screen.dart~~ ✅
- [x] Keep `Scaffold.floatingActionButton`, but add the shared bottom-nav FAB inset.
