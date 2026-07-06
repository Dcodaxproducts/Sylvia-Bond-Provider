# Provider Test Account

Last updated: 2026-07-04

## QA Provider

Use this account only for provider-app API and UI testing.

| Field | Value |
| --- | --- |
| Email | `provider.qa.20260623122252@dcodax.net` |
| Password | Ask the project owner; do not store in repo. |
| Name | `QA Provider Test` |
| Business name | `QA Provider Test Store` |
| Business category | `Gift Supplier` |
| Business category ID | `cmq6aemek0004ugchmg2qj0ee` |
| Phone | `+15550109236` |
| Business address | `12 Test Market Street, Lahore` |
| Tax ID | `QA-TAX-2026` |
| Location | `lat: 31.5204`, `lng: 74.3587` |
| Fulfillment methods | `PICKUP`, `DELIVERY` |
| Auto accept orders | `false` |

## Shafique Email QA Provider

This account uses a real email inbox so OTP delivery can be checked manually.

| Field | Value |
| --- | --- |
| Email | `shafiquecbl@gmail.com` |
| Password | Ask the project owner; do not store in repo. |
| Name | `Shafique QA Provider` |
| Business name | `Shafique QA Provider Store 20260703104635` |
| Business category | `Gift Supplier` |
| Business category ID | `cmr3fwqot0002hwch4k7vgsrx` |
| Phone | `+1555104635` |
| Business address | `12 Test Market Street, Lahore` |
| Tax ID | `SHAFIQUE-QA-20260703104635` |
| Location | `lat: 31.5204`, `lng: 74.3587` |
| Fulfillment methods | `PICKUP`, `DELIVERY` |
| Auto accept orders | `false` |

Live registration result on 2026-06-23:

| Step | Result |
| --- | --- |
| `POST /api/v1/auth/providers/register` | Returned `success=true`, `message="Provider application submitted for Super Admin approval."`, and included `accessToken`, `refreshToken`, and `user` in `data`. |
| `POST /api/v1/auth/login` with the saved email/password | Returned `success=false`, `error.code="EMAIL_NOT_VERIFIED"`, `error.user_verified=0`. |
| `POST /api/v1/auth/resend-verification-email` | Returned `success=true`, `delivery="OTP_SENT_IF_ELIGIBLE"`, and `nextStep="Use the 6-digit verification OTP to complete email verification."`. |
| `POST /api/v1/auth/verify-reset-otp` with received OTPs | `611878` returned `Invalid or expired OTP`; `887250` returned `success=true`, `message="Email verified successfully"`. |
| `POST /api/v1/auth/login` after email verification | Returned `success=false`, `message="Provider account is pending Super Admin approval"`, `error.code="ForbiddenException"`. |
| `POST /api/v1/auth/login` after Super Admin approval | Returned `success=true`, `message="Login successful"`, and included `accessToken`, `refreshToken`, and `user` in `data`. |
| `GET /api/v1/provider-business-categories/lookup?limit=5&isActive=true` on 2026-06-24 | Returned `success=true`, five active categories, including `Gift Supplier`, `Florist`, `Experiences`, and `Logistics`. |
| `GET /api/v1/provider/dashboard` with approved provider bearer token | Returned `success=true`, `message="Provider dashboard fetched successfully."`, with `operationalSummary`, `performance`, `provider`, and empty `recentOrders` data. |
| `GET /api/v1/provider/inventory/lookup` with approved provider bearer token | Returned `success=true`, `message="Provider inventory lookup fetched successfully"`, with empty `data` for the current QA account. |
| `GET /api/v1/provider/offers?limit=20` with approved provider bearer token | Returned `success=true`, `message="Promotional offers fetched successfully"`, `dataLength=0`, and pagination meta total `0`. |
| `GET /api/v1/provider/orders/history?limit=5` with approved provider bearer token | Returned `success=true`, empty `data`, and pagination meta total `0`. |
| `GET /api/v1/provider/orders/performance?range=THIS_WEEK` with approved provider bearer token | Returned zero completion/revenue/order counts with `currency="PKR"`. |
| `GET /api/v1/provider/orders/analytics/revenue?range=WEEKLY` with approved provider bearer token | Returned zero `totalRevenue`, `currency="PKR"`, and one zero-value chart point. |
| `GET /api/v1/provider/orders/analytics/ratings` with approved provider bearer token | Returned zero `averageRating`, zero `reviewCount`, and distribution keys `1` through `5`. |
| `GET /api/v1/provider/orders/recent?limit=5` with approved provider bearer token | Returned `success=true` with empty `data`. |
| `GET /api/v1/provider/orders/export?format=CSV` with approved provider bearer token | Returned CSV header row. |
| `GET /api/v1/auth/me` with approved provider bearer token on 2026-06-24 | Returned `success=true`, `role="PROVIDER"`, `isVerified=true`, `provider.approvalStatus="APPROVED"`, and `provider.status="ACTIVE"`. |
| `GET /api/v1/provider/business-info` with approved provider bearer token on 2026-06-24 | Returned `businessName="Shafique QA Provider Store"`, category `Gift Supplier`, fulfillment methods `PICKUP` and `DELIVERY`, and `verificationRequired=false`. PATCH was not live-mutated. |
| `GET /api/v1/provider/payouts/summary` with approved provider bearer token on 2026-06-24 | Returned `success=true`, `currency="USD"`, and zero values for `failedPayouts`, `pendingPayouts`, and `totalPaidOut`. |
| `GET /api/v1/provider/payouts?limit=5` with approved provider bearer token on 2026-06-24 | Returned `success=true`, empty `data`, and pagination meta total `0`. |
| `GET /api/v1/provider/payout-methods` with approved provider bearer token on 2026-06-24 | Returned `success=true`, `primary=null`, and empty `methods`. |
| `GET /api/v1/provider/payouts/preview?amount=1250` with approved provider bearer token on 2026-06-24 | Returned HTTP 400 because the QA provider has no payout method yet. |
| `GET /api/v1/provider/reviews/summary` with approved provider bearer token on 2026-06-24 | Returned `success=true`, `averageRating=0`, `reviewCount=0`, and zero star distribution. |
| `GET /api/v1/provider/reviews/filter-options` with approved provider bearer token on 2026-06-24 | Returned ratings `5` through `1` and response filters `ALL`, `WITH_RESPONSE`, and `WITHOUT_RESPONSE`. |
| `GET /api/v1/provider/reviews?limit=5` with approved provider bearer token on 2026-06-24 | Returned `success=true`, empty `data`, and pagination meta total `0`. |
| `POST /api/v1/provider/inventory` with approved provider bearer token on 2026-06-30 | Created QA inventory item `cmr0mcfld000v2f4bu9j43tjy`; `GET /api/v1/provider/inventory/lookup` returned `dataLength=3` afterward. |
| `POST /api/v1/provider/offers` with approved provider bearer token on 2026-06-30 | Created QA offer `cmr0mchtd000x2f4blcsheqh2`; `GET /api/v1/provider/offers?limit=20` returned `dataLength=1` afterward. |
| `POST /api/v1/provider/inventory` with approved provider bearer token on 2026-07-01 | Re-seeded data after backend cleanup. Created `QA API Gift Hamper 20260701091330` (`cmr1uyt8e0019j54bfpvo1mus`) and `QA API Floral Bundle 20260701091330` (`cmr1uyvhn001bj54b0zj96sub`) using gift category `cmqhmyj97000dvkchbxvx17d5`. `GET /api/v1/provider/inventory/lookup?limit=20` returned `2` items afterward. |
| `POST /api/v1/provider/offers` with approved provider bearer token on 2026-07-01 | Re-seeded offers from the new inventory items. Created `QA Hamper Launch 20260701091330` (`cmr1uyxo8001dj54bzpzezcwn`) and `QA Floral Boost 20260701091330` (`cmr1uyzth001fj54bydvwtd1w`); backend returned both with `PENDING` status. `GET /api/v1/provider/offers?limit=20` returned `2` offers afterward. |
| `POST /api/v1/auth/providers/register` with `shafiquecbl@gmail.com` on 2026-07-03 | Re-created the provider account with the same email and fresh phone/tax/business values. Returned `success=true`, `message="Provider application submitted for Super Admin approval."`, and included access/refresh tokens in `data`. Tokens were not saved. |
| `POST /api/v1/auth/login` after 2026-07-03 re-registration | Returned `success=false`, `message="Please verify your email before login"`, and `error.code="EMAIL_NOT_VERIFIED"`. |
| `POST /api/v1/auth/resend-verification-email` after 2026-07-03 re-registration | Returned `success=true`, `delivery="EMAIL"`, and `nextStep="Check your inbox for a 6-digit verification code."`. |
| `POST /api/v1/auth/verify-reset-otp` with OTP `123456` on 2026-07-03 | Returned `success=true`, `message="Email verified successfully"`. |
| `POST /api/v1/auth/login` after OTP `123456` verification | Returned `success=false`, `message="Provider account is pending Super Admin approval"`, and `error.code="ForbiddenException"`. |
| `POST /api/v1/auth/login` after backend approval on 2026-07-03 | Returned `success=true`, `message="Login successful"`, `isVerified=true`, `isApproved=true`, and included fresh access/refresh tokens in `data`. Tokens were not saved. |
| Support live verification on 2026-07-04 | Login succeeded for `shafiquecbl@gmail.com`; `GET /api/v1/chats?limit=20` returned 12 historical support threads. The app-preferred existing support thread `cmr4lhtor001s0n4b0s0fbma1` was reused, `POST /api/v1/chats/threads/{id}/messages` persisted `Provider support live verification 20260704132611`, `GET /api/v1/chats/threads/{id}/messages` re-fetched it, and reopening selected the same thread. |

Next action:

1. Login with `shafiquecbl@gmail.com` and the QA password from the project owner when provider API/UI testing needs a fresh session.
2. Do not persist copied tokens; generate a fresh session by logging in.

## Current Status

The first generated QA provider account exists, but it is not verified yet.

For the generated `@dcodax.net` QA email, backend mail delivery returned `Email service is unavailable`, so public email verification cannot be completed for that account right now. The Gmail QA account is email-verified, Super Admin approved, and can fetch the provider dashboard.

On 2026-07-03, live login was rechecked for both saved QA accounts. Both accounts returned `Invalid credentials` with `UnauthorizedException`, so support chat live verification could not continue because no bearer token was issued.

Later on 2026-07-03, the Gmail QA provider was re-registered with the same email address. Registration succeeded, OTP `123456` verified the email successfully, and login was blocked by Super Admin approval.

On 2026-07-03 at 17:20 PKT, login was rechecked for both saved QA accounts. Both returned `success=false` with `error.code="InternalServerError"`. The backend error text referenced Prisma failing because database column `users.is_verified` did not exist, so no bearer token could be generated for support/chat live verification.

Later on 2026-07-03, backend fixed the login blocker. The Gmail QA account initially returned `EMAIL_NOT_VERIFIED`; verifying a stale `123456` OTP failed until `POST /api/v1/auth/resend-verification-email` generated a fresh verification code. After that, `123456` verified successfully and login returned an approved provider session.

On 2026-07-04, Support live verification passed against the approved Gmail QA account. Backend still has 12 historical support threads from previous duplicate-creation attempts, but the app-preferred support thread selection reuses `cmr4lhtor001s0n4b0s0fbma1` and the Customer Chat UI collapse logic keeps those duplicates to one visible Support Chat row.

Do not save access or refresh tokens in this document. Tokens are short-lived and should be generated by logging in after the account is verified.

## Live Verification

Executed against `https://gift.dcodax.net/` on 2026-06-23.

| Step | Result |
| --- | --- |
| `GET /api/v1/provider-business-categories/lookup?limit=5` | Returned active categories, including `Gift Supplier` with ID `cmq6aemek0004ugchmg2qj0ee`. |
| `POST /api/v1/auth/providers/register` | Returned `success=false`, `message="Email service is unavailable"`. |
| `POST /api/v1/auth/login` with the saved email/password | Returned `success=false`, `error.code="EMAIL_NOT_VERIFIED"`, `error.user_verified=0`. |
| Repeat `POST /api/v1/auth/providers/register` with same email | Returned `success=false`, `message="User already exists"`, confirming the account exists. |
| `POST /api/v1/auth/resend-verification-email` | Returned `ServiceUnavailableException` because mail service is unavailable. |
| `POST /api/v1/auth/forgot-password` | Returned `ServiceUnavailableException` because mail service is unavailable. |
| `POST /api/v1/auth/verify-reset-otp` with `123456`, `000000`, `111111` | Returned `Invalid or expired OTP`. |
| Recheck `POST /api/v1/auth/verify-reset-otp` with `123456`, `000000` | Returned `Invalid or expired OTP`; public test-mode OTP is not enabled. |
| `POST /api/v1/auth/verify-email` with `123456`, `000000` and no bearer token | Returned `Missing bearer token`; this endpoint requires an authenticated token. |
| `GET /api/v1/provider/dashboard` | Skipped for this account because no verified-login token is available yet. |

## Expected App Behavior

Until the account is verified:

1. Login with this email/password should call the real login endpoint.
2. The backend should return `EMAIL_NOT_VERIFIED`.
3. The app should route to account OTP verification.
4. Resend verification should fail with a backend service-unavailable message until mail delivery is fixed.
5. Dashboard should not open because no bearer token is returned.

After backend mail service or admin verification is available:

1. Complete email verification for this account.
2. Login should return an access token and refresh token.
3. The app should persist the session through `SessionRepo`.
4. `GET /api/v1/provider/dashboard` should return authenticated provider dashboard data with the saved bearer token.
