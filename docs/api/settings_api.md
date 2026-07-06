# Settings / Business Info API

Last updated: 2026-06-29

Settings now uses live provider APIs for profile, business info, and notification preferences while keeping
the existing local settings hub sections, contact cards, and privacy copy as app-owned UI data.

## Endpoints

### `GET /api/v1/auth/me`

Fetches the authenticated provider user profile.

Live response shape:

```json
{
  "success": true,
  "message": "Profile fetched successfully.",
  "data": {
    "id": "cmqqc2bh6000jo34bn5c4l5yv",
    "email": "shafiquecbl@gmail.com",
    "firstName": "Shafique",
    "lastName": "QA Provider",
    "fullName": "Shafique QA Provider",
    "phone": "+15550109237",
    "avatarUrl": null,
    "role": "PROVIDER",
    "isActive": true,
    "isVerified": true,
    "provider": {
      "approvalStatus": "APPROVED",
      "status": "ACTIVE",
      "memberSince": "2026-06-23T07:38:55.002Z"
    }
  }
}
```

### `PATCH /api/v1/auth/me`

Updates mutable profile fields only.

Supported body:

```json
{
  "firstName": "Julian",
  "lastName": "Rivers",
  "phone": "+15551234567",
  "avatarUrl": "https://cdn.yourdomain.com/provider-avatars/julian.png"
}
```

### `GET /api/v1/provider/business-info`

Fetches the authenticated provider business profile.

Live response shape:

```json
{
  "success": true,
  "message": "Business information fetched successfully.",
  "data": {
    "businessName": "Shafique QA Provider Store",
    "legalName": null,
    "taxId": "SHAFIQUE-QA-2026",
    "businessCategoryId": "cmq6aemek0004ugchmg2qj0ee",
    "businessCategory": {
      "id": "cmq6aemek0004ugchmg2qj0ee",
      "name": "Gift Supplier"
    },
    "email": "shafiquecbl@gmail.com",
    "phone": "+15550109237",
    "businessAddress": "12 Test Market Street, Lahore",
    "serviceArea": null,
    "headquarters": "31.5204,74.3587",
    "website": null,
    "storeAddress": {
      "line1": "12 Test Market Street, Lahore",
      "city": null,
      "state": null,
      "country": null,
      "postalCode": null,
      "latitude": null,
      "longitude": null
    },
    "businessHours": [],
    "fulfillmentMethods": ["PICKUP", "DELIVERY"],
    "autoAcceptOrders": false,
    "verificationRequired": false
  }
}
```

### `PATCH /api/v1/provider/business-info`

Updates mutable business fields only.

Supported body:

```json
{
  "businessName": "Global Logistics Solutions",
  "legalName": "Global Logistics Solutions LLC",
  "taxId": "XX-XXXXXXX",
  "businessCategoryId": "category_id",
  "email": "ops@globallogistics.com",
  "phone": "+1 (555) 012-3456",
  "businessAddress": "123 Main Street",
  "serviceArea": "New York, USA",
  "headquarters": "New York, USA",
  "website": "https://www.sylviabond.com",
  "storeAddress": {
    "line1": "123 Main Street",
    "city": "New York",
    "state": "NY",
    "country": "US",
    "postalCode": "10001"
  },
  "businessHours": [
    {
      "day": "MONDAY",
      "isOpen": true,
      "openTime": "09:00",
      "closeTime": "18:00"
    }
  ],
  "fulfillmentMethods": ["PICKUP", "DELIVERY"],
  "autoAcceptOrders": false
}
```

`approvalStatus`, `status`, and `verificationRequired` are read-only app fields. They are parsed when present but are not included in update request models.

## Current Business Info UI

`BusinessInfoScreen` is a pushed route owned by `features/business_info`. It now renders a full provider profile form:

- general profile/contact fields
- provider business category dropdown using `CategoryController`
- store address fields
- weekly business hours editor
- fulfillment method selector for current backend values `PICKUP` and `DELIVERY`
- auto-accept toggle

The save action builds `BusinessInfoRequestModel` from widget-owned form state and submits through
`BusinessInfoController.updateBusinessInfo()`.

### `GET /api/v1/notifications/preferences`

Fetches notification preferences for the authenticated account. The provider settings screen currently uses
the provider-specific nested groups and ignores the shared customer toggles until a provider UI needs them.

Live provider response includes:

```json
{
  "success": true,
  "data": {
    "pushEnabled": true,
    "emailEnabled": true,
    "smsEnabled": false,
    "dealUpdatesEnabled": true,
    "birthdayRemindersEnabled": true,
    "deliveryUpdatesEnabled": true,
    "newContactAlertsEnabled": true,
    "providerOrderAlerts": {
      "newOrders": true,
      "orderCancellations": true,
      "orderDelays": false
    },
    "providerAccountActivity": {
      "securityAlerts": true,
      "loginFromNewDevice": true
    },
    "providerMarketingUpdates": {
      "weeklyPerformanceSummary": true,
      "newFeatureAnnouncements": false,
      "promotionalOffers": false
    }
  }
}
```

### `PATCH /api/v1/notifications/preferences`

Updates notification preferences for the authenticated account. `UserSettingsScreen` keeps toggle changes as a
draft and sends the provider groups when the user taps Save Changes.

Supported provider body:

```json
{
  "providerOrderAlerts": {
    "newOrders": true,
    "orderCancellations": true,
    "orderDelays": false
  },
  "providerAccountActivity": {
    "securityAlerts": true,
    "loginFromNewDevice": true
  },
  "providerMarketingUpdates": {
    "weeklyPerformanceSummary": true,
    "newFeatureAnnouncements": false,
    "promotionalOffers": false
  }
}
```

## Architecture

- `SettingsRepo` takes primitive `Map<String, dynamic>` request bodies and returns only `ApiResult<Response>`.
- `SettingsServiceImpl` parses response envelopes into app models and serializes request models with `toJson()`.
- Notification preference API mapping lives on `NotificationSettingModel` fields (`apiGroup`, `apiKey`), and `NotificationPreferencesRequestModel` serializes the nested provider payload.
- `SettingsController` owns plain state and loading flags only. It does not own `TextEditingController`, `GlobalKey<FormState>`, `ApiClient`, `SharedPreferences`, or `SharedKeys`.
- Settings model files are split by responsibility under `lib/features/settings/data/model/`; `models.dart` is only a barrel export.

## Live Verification

Executed against `https://gift.dcodax.net/` with the approved Gmail QA provider account.

| Step | Result |
| --- | --- |
| `POST /api/v1/auth/login` | Returned `success=true`, `message="Login successful"` and a bearer token for the session. Token was not saved. |
| `GET /api/v1/auth/me` | Returned provider profile for `shafiquecbl@gmail.com`, `role="PROVIDER"`, `isVerified=true`, `provider.approvalStatus="APPROVED"`, `provider.status="ACTIVE"`. |
| `GET /api/v1/provider/business-info` | Returned `businessName="Shafique QA Provider Store"`, category `Gift Supplier`, fulfillment methods `PICKUP` and `DELIVERY`, and `verificationRequired=false`. |
| `GET /api/v1/notifications/preferences` on 2026-06-29 | Returned `success=true` with `providerOrderAlerts`, `providerAccountActivity`, and `providerMarketingUpdates` groups. Token was not saved. |
| `PATCH /api/v1/auth/me` | Not live-mutated. Covered by repository/service/controller tests. |
| `PATCH /api/v1/provider/business-info` | Not live-mutated. Covered by repository/service/controller tests and request serialization checks. |
| `PATCH /api/v1/notifications/preferences` | Not live-mutated. Covered by repository/service/controller tests and request serialization checks. |

## Verification Commands

```bash
fvm flutter test test/features/settings/settings_api_integration_test.dart
fvm flutter test test/features/settings/settings_screen_test.dart
fvm flutter analyze
fvm flutter test
```
