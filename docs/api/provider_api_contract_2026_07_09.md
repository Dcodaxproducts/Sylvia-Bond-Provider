# Provider API Contract Refresh

Last verified: 2026-07-11

## Category Lookup Migration

Backend removed the dedicated category `/lookup` routes. Dropdown requests now use each base route with
`lookup=true`.

| Dropdown | Request | Provider access | Result |
| --- | --- | --- | --- |
| Provider business category | `GET /api/v1/provider-business-categories?lookup=true` | Public | HTTP 200, four `{id, name}` records |
| Gift category | `GET /api/v1/gift-categories?lookup=true` | Approved provider bearer token | HTTP 403, `ForbiddenException` |

The provider business category response included `Experiences`, `Florist`, and `Gift Supplier`. Signup was
also manually confirmed to show these values after the app route migration.

The gift category request returned:

```json
{
  "success": false,
  "message": "Your role does not have access to this action",
  "error": {
    "code": "ForbiddenException"
  }
}
```

## App Impact

- Signup business category selection works.
- Add/Edit Item cannot load gift categories for an approved provider.
- Inventory create/update requires a gift `categoryId`, so the item workflow is blocked at category selection.
- Provider business category IDs must not be used as gift category IDs; they represent different resources.
- The app must keep the real empty/error state. It must not restore dummy categories or hardcoded IDs.

## Backend Action Required

Backend must either:

1. Allow the `PROVIDER` role to call `GET /api/v1/gift-categories?lookup=true`, or
2. Expose a provider-safe gift-category lookup endpoint returning `{id, name}` records.

After the permission or route is updated, re-run the approved-provider request and verify HTTP 200 before
considering the Items category flow unblocked.

Current Swagger explicitly allows the gift-category list only for `SUPER_ADMIN` or `ADMIN` with
`giftCategories.read`. No provider-specific gift-category route is currently documented.

## Message For Backend Team

> The provider app Add/Edit Item flow requires valid gift category IDs. The app now calls
> `GET /api/v1/gift-categories?lookup=true`, but current Swagger allows only `SUPER_ADMIN` or `ADMIN` with
> `giftCategories.read`, and an approved provider receives HTTP 403. There is no provider-safe gift-category
> endpoint. Please either allow `PROVIDER` access to the active `{id, name}` lookup response only, or expose a
> provider route such as `GET /api/v1/provider/gift-categories?lookup=true`. Provider business category IDs
> cannot be used as item gift category IDs. Please confirm the final route/permission after deployment so the
> mobile flow can be live-verified.

## Token Handling

The live check used a fresh login session for the approved QA provider. Access and refresh tokens were kept
in shell memory only and were not written to the repository.
