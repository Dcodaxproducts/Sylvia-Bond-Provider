# Checklist: consumer-home-load

> **Status:** 8/8 files done
> **Pattern:** Consumer app dashboard loads `GET /api/v1/customer/home`
> **Correct pattern:** `Controller -> Service -> Repository -> ApiClient`; endpoint in `Endpoints`; service returns plain model

---

### ~~lib/core/utils/endpoints.dart~~ ✅
- ~~Add `customerHome = 'api/v1/customer/home'`~~

---

### ~~lib/features/home/data/model/customer_home_model.dart~~ ✅
- ~~Add flexible response model for categories and gift sections from customer home~~

---

### ~~lib/features/home/data/repository/home_repo.dart~~ ✅
- ~~Add home repo contract~~

---

### ~~lib/features/home/data/repository/home_repo_impl.dart~~ ✅
- ~~Add thin `ApiClient.get(Endpoints.customerHome)` implementation~~

---

### ~~lib/features/home/domain/service/home_service.dart~~ ✅
- ~~Add home service contract returning `CustomerHomeModel?`~~

---

### ~~lib/features/home/domain/service/home_service_impl.dart~~ ✅
- ~~Decode API envelope and return plain `CustomerHomeModel?`~~

---

### ~~lib/features/home/presentation/controller/home_controller.dart~~ ✅
- ~~Load customer home on controller init, expose loading/error/data~~

---

### ~~lib/features/home + DI/widgets~~ ✅
- ~~Register `HomeBinding`, load `HomeController` in `HomeScreen`, pass API data into sections~~
