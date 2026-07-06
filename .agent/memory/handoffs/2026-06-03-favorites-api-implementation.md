# Handoff: Favorites API Implementation

## Completed
- Confirmed Swagger favorites-related endpoints:
  - `GET /api/v1/customer/wishlist`
  - `POST /api/v1/customer/wishlist/{giftId}`
  - `DELETE /api/v1/customer/wishlist/{giftId}`
- Added `FavoriteGiftModel`.
- Added wishlist repo/service/controller/binding stack:
  - `FavoriteRepo` + `FavoriteRepoImpl`
  - `FavoriteService` + `FavoriteServiceImpl`
  - `FavoriteController`
  - `FavoritesBinding`
- Registered `FavoritesBinding` in `get_di.dart`.
- Hooked `FavoritesScreen` to controller state with loading/empty/reload states.
- Added wishlist remove action from favorites cards using `ProductCard` favorite button callback.
- Made `ProductCard`/`FavoriteButton` callback-capable and still default-compatible.
- Added `docs/api/favorites_api.md`.
