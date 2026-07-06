# Order & Payment API

Source: `https://gift.dcodax.net/docs-json`

## Orders

### `GET /api/v1/customer/orders`
Query: `page`, `limit`, `search`, `type`

### `GET /api/v1/customer/orders/{id}`

## Money Gifts (Send Money)

### `GET /api/v1/customer/money-gifts`
Query: `page`, `limit`, `search`

### `POST /api/v1/customer/money-gifts`
Body:

```json
{
  "recipientId": "contact-id",
  "amount": 120,
  "currency": "USD",
  "paymentMethod": "card",
  "message": "Happy birthday!"
}
```

`paymentMethod`: `card` | `wallet` | `bank_transfer`.

### `GET /api/v1/customer/money-gifts/{id}`

## Payment Intent APIs

### `POST /api/v1/customer/payments/create-intent`
Body:

```json
{
  "amount": 120,
  "currency": "USD",
  "paymentMethod": "stripe"
}
```

### `POST /api/v1/customer/payments/confirm`
Body:

```json
{
  "paymentIntentId": "pi_...",
  "paymentMethodId": "pm_..."
}
```
