# Checklist: favorites-api-implementation

> **Status:** 6/6 files done
> **Pattern:** `Controller -> Service -> Repository -> ApiClient`
> **Correct pattern:** Favorites owns wishlist APIs, returns plain favorite models and toggles.

---

### ~~lib/core/utils/endpoints.dart~~
- [x] Add `customerWishlist` and `customerWishlistItem` endpoints.

### ~~lib/features/favorites/data/model/favorite_gift_model.dart~~
- [x] Add wishlist gift model with API-to-UI field mapping and display helpers.

### ~~lib/features/favorites/data/repository/favorite_repo.dart + favorite_repo_impl.dart~~
- [x] Add `getWishlist`, `addToWishlist`, and `removeFromWishlist` methods.

### ~~lib/features/favorites/domain/service/favorite_service.dart + favorite_service_impl.dart~~
- [x] Parse wishlist responses and expose bool mutations for add/remove.

### ~~lib/features/favorites/presentation/controller/favorite_controller.dart~~
- [x] Add load/add/remove state + list state using controller pattern.

### ~~lib/features/favorites/domain/binding/favorites_binding.dart + lib/core/helper/get_di.dart~~
- [x] Register favorites stack in DI.

### ~~Favorites UI + shared card wiring~~
- [x] Replace `dummy` favorites list with controller data and API-backed load state.
- [x] Add remove action through `ProductCard` favorite affordance.
- [x] Make shared `ProductCard/FavoriteButton` accept optional favorite action callback.

### Verification
- [x] Document endpoint list under `docs/api/favorites_api.md`.
