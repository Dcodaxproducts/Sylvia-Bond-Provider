# Favorites API

Source: `https://gift.dcodax.net/docs-json`

## Wishlist / Favorites

### `GET /api/v1/customer/wishlist`
Lists customer-visible wishlist gifts.

### `POST /api/v1/customer/wishlist/{giftId}`
Adds the gift to the authenticated customer wishlist.

### `DELETE /api/v1/customer/wishlist/{giftId}`
Removes the gift from the authenticated customer wishlist.
