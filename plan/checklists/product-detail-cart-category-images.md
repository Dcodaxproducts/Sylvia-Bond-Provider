# Checklist: product-detail-cart-category-images

> **Status:** 7/8 files done
> **Pattern:** customer marketplace data → service/repo → focused controller → UI
> **Correct pattern:** endpoints in `Endpoints`, repo returns `ApiResult<Response>`, service unwraps models, controller owns UI mutation state

---

### ~~lib/features/home/data/model/customer_home_model.dart~~ ✅
- [x] Add customer gift detail and variant response models for `/customer/gifts/{id}`

---

### ~~lib/core/utils/endpoints.dart~~ ✅
- [x] Add `customerGift` prefix endpoint

---

### ~~lib/features/home/data/repository/home_repo.dart~~ ✅
- [x] Add `getCustomerGift(String id)` contract

---

### ~~lib/features/home/data/repository/home_repo_impl.dart~~ ✅
- [x] Implement `getCustomerGift`

---

### ~~lib/features/home/domain/service/home_service.dart~~ ✅
- [x] Add `getCustomerGift(String id)` contract returning `CustomerGiftDetailModel?`

---

### ~~lib/features/home/domain/service/home_service_impl.dart~~ ✅
- [x] Implement detail response unwrapping

---

### ~~lib/features/gifts/presentation/controller/product_detail_controller.dart~~ ✅
- [x] Add focused controller for gift detail load, variant selection, quantity, and add-to-cart request state

---

### UI wiring
- [x] Register product detail controller in `GiftsBinding`
- [x] Refactor `ProductDetailScreen` to real detail data and cart mutation
- [x] Pass typed route params from all product detail navigation points
- [ ] Show category image on home category pills
- [ ] Constrain empty-cart browse button size
