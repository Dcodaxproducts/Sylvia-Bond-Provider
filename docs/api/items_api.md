# Items / Inventory API

## Implemented UI Paths

- Inventory list: `GET /api/v1/provider/inventory`
- Inventory stats: `GET /api/v1/provider/inventory/stats`
- Inventory lookup: `GET /api/v1/provider/inventory/lookup`
- Gift category lookup for item category ids: `GET /api/v1/gift-categories?lookup=true`
- Create item: `POST /api/v1/provider/inventory`
- Item detail: `GET /api/v1/provider/inventory/{id}`
- Update item / availability: `PATCH /api/v1/provider/inventory/{id}`
- Delete item: `DELETE /api/v1/provider/inventory/{id}`

## Create Item Payload

Required:

```json
{
  "name": "Luxury Perfume",
  "price": 99.99,
  "categoryId": "gift_category_id"
}
```

Optional:

```json
{
  "description": "Long-lasting premium fragrance.",
  "shortDescription": "Premium fragrance gift.",
  "currency": "USD",
  "imageUrls": ["https://cdn.example.com/item.png"],
  "variants": [{"name": "50ml", "price": 129.99}]
}
```

Swagger does not expose a simple `stock` or `stockLimit` field for create/update item, so the app does not serialize stock from Add Item.

## UI Notes

- Add Item uses `UploadPicker` with `UploadFolder.providerItemImages`; uploaded public URLs are serialized by Items request models.
- Item categories use gift category ids, not provider business categories.
- Inventory cards open `EditItemScreen`, which loads detail before update/delete.

## Current Backend Blocker

The provider app is wired to the current base-route lookup contract, but the 2026-07-11 Swagger allows
`GET /api/v1/gift-categories?lookup=true` only for `SUPER_ADMIN` or `ADMIN` with
`giftCategories.read`. The last approved-provider live request returned HTTP 403, and Swagger exposes no
provider-safe gift-category route.

Until backend grants provider lookup access or exposes a provider-specific endpoint, Add/Edit Item cannot
obtain a valid `categoryId`. The app must not substitute provider business category ids, dummy categories,
or hardcoded gift category ids.
