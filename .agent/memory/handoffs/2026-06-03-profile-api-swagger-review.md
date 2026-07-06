# Handoff: profile/address/user Swagger review

## Source
- Swagger UI: `https://gift.dcodax.net/docs`
- Swagger JSON: `https://gift.dcodax.net/docs-json`
- API title/version: `Gift App Backend` `0.1.0`

## Findings
- No standalone customer `/profile` path exists in Swagger.
- Customer profile is handled by `GET /api/v1/auth/me` and `PATCH /api/v1/auth/me`.
- Customer addresses are handled by `05 Customer - Addresses` under `/api/v1/customer/addresses`.
- User-related endpoints split into public registration, admin user management, customer user safety, and admin user-safety moderation.
- Current app `Endpoints` already has `authUserRegister` and `authMe`.
- Current app `Endpoints` does not yet define customer address, admin user-management, or user-safety endpoint constants.

## Tooling Note
- `code-review-graph` was required by repo instructions but unavailable.
- `pip` and `pip3` were also unavailable, so CRG could not be installed in this environment.
