# Checklist: consumer-dashboard-real-data

> **Status:** 9/9 files done
> **Pattern:** no dummy data on consumer dashboard/categories; use customer marketplace APIs
> **Correct pattern:** `Controller -> Service -> Repository -> ApiClient`; endpoints in `Endpoints`; service returns plain models/lists

---

### ~~lib/core/utils/endpoints.dart~~ ✅
- ~~Add customer categories, gifts, discounted gifts endpoints~~

---

### ~~lib/features/home/data/repository/home_repo.dart + impl~~ ✅
- ~~Add category/gift repo pass-through methods~~

---

### ~~lib/features/home/domain/service/home_service.dart + impl~~ ✅
- ~~Add category/gift service methods returning plain lists~~

---

### ~~lib/features/home/presentation/controller/home_controller.dart~~ ✅
- ~~Merge customer home with real marketplace fallback endpoints and expose section lists~~

---

### ~~lib/features/home/presentation/view/home.dart~~ ✅
- ~~Render only real API sections; remove dummy fallback assumptions~~

---

### ~~lib/features/home/presentation/widgets~~ ✅
- ~~Remove dummy product/category fallbacks from main dashboard sections~~

---

### ~~lib/features/categories/presentation/view/categories_screen.dart~~ ✅
- ~~Load real backend categories from `HomeController`~~

---

### ~~lib/features/categories/presentation/view/discounted_products_screen.dart~~ ✅
- ~~Use real discounted gifts from `HomeController`~~

---

### ~~lib/features/categories/presentation/view/category_products_screen.dart~~ ✅
- ~~Load real category/best-seller gifts through `HomeController`~~
