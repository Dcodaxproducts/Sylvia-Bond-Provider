# Contacts API

Source: `https://gift.dcodax.net/docs-json`

## Contacts

### `GET /api/v1/customer/contacts`
Query: `page`, `limit`, `search`, `relationship`, `sortBy`, `sortOrder`.

### `POST /api/v1/customer/contacts`
Body:

```json
{
  "name": "Alex Anderson",
  "relationship": "Friend",
  "phone": "+1 555 012 3456",
  "email": "alex@example.com",
  "address": "123 Main St",
  "likes": "Books, flowers, chocolate",
  "avatarUrl": "https://example.com/avatar.png",
  "birthday": "1990-02-11",
  "notes": "Optional notes"
}
```

`name` is required.

### `GET /api/v1/customer/contacts/{id}`

### `PATCH /api/v1/customer/contacts/{id}`
Body matches `POST /api/v1/customer/contacts`; fields are optional.

### `DELETE /api/v1/customer/contacts/{id}`
