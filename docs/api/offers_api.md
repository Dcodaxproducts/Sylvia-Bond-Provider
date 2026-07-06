# Offers API Contract

Source: `https://gift.dcodax.net/docs-json`

Updated: 2026-07-01

## Provider Endpoints

- `GET /api/v1/provider/offers`
- `POST /api/v1/provider/offers`
- `GET /api/v1/provider/offers/{id}`
- `PATCH /api/v1/provider/offers/{id}`
- `DELETE /api/v1/provider/offers/{id}`

## List Query

Supported query params:

- `page`
- `limit`
- `search`
- `status`: `ALL`, `ACTIVE`, `SCHEDULED`, `EXPIRED`, `INACTIVE`, `PENDING`, `REJECTED`
- `itemId`
- `sortBy`: `createdAt`, `startDate`, `endDate`, `title`
- `sortOrder`: `ASC`, `DESC`

## Create Body

`CreateProviderOfferDto` requires:

- `itemId`
- `title`
- `discountType`: `PERCENTAGE` or `FIXED_AMOUNT`
- `discountValue`
- `startDate`

Optional:

- `description`
- `endDate`
- `eligibilityRules`
- `isActive`

## Current App State

The data/repo/service/controller API layer is wired and tested.

`CreateOfferScreen` now collects a real inventory item from `GET /api/v1/provider/inventory/lookup`,
required title, discount type/value, start date, optional end date, eligibility rules, and active state.
Submit calls `OffersController.createOffer()` and only returns to the offers list after the controller returns a
created offer.

Offer cards now open `OfferDetailScreen`, which loads details through `GET /api/v1/provider/offers/{id}` and
supports delete through `DELETE /api/v1/provider/offers/{id}` plus status activation/deactivation through
`PATCH /api/v1/provider/offers/{id}`.

`OfferDetailScreen` now opens `EditOfferScreen`. The edit route loads the existing offer detail, pre-fills
editable fields, keeps form primitives in the widget layer, and submits full updates through
`OffersController.updateOffer()` / `PATCH /api/v1/provider/offers/{id}`.
