# Handoff: Provider API Research

> Date: 2026-06-23
> Repo: `/Volumes/Data/WORK/Dcodax/Sylvia-Bond-Provider`
> Source docs: `http://167.253.157.71:3000/docs`

## Completed

- Read repo brain, Flutter skill, architecture/workflow docs, registry, and decisions.
- Pulled OpenAPI JSON from `http://167.253.157.71:3000/docs-json`.
- Confirmed `https://gift.dcodax.net/docs-json` serves the same spec.
- Confirmed current base URL can stay `https://gift.dcodax.net/`.
- Confirmed protected provider endpoints return `401 Missing bearer token` without JWT.
- Confirmed public provider business category lookup returns live categories.
- Added consolidated research doc:
  - `docs/api/provider_api_research.md`
- Added active checklist:
  - `.agent/plan/checklists/provider-api-integration.md`
- Logged decision:
  - "Provider API Integration Uses Swagger Self-Service Namespace"

## Key Findings

- Provider self-service namespace is singular `/api/v1/provider/...`.
- Plural `/api/v1/providers/...` is admin provider management and should not be wired into this provider app.
- Response envelope is usually `success`, `data`, `message`, and optional `meta`.
- Error `message` can be a string or list. `ApiErrorParser` currently handles string only for top-level `message`, so core API hardening should be first.
- Several provider responses lack explicit Swagger schema/examples. Parse defensively and verify with authenticated calls feature-by-feature.

## Next

Start implementation at `.agent/plan/checklists/provider-api-integration.md`:

1. Core API parser/endpoints.
2. Auth/session and provider registration.
3. Signup category lookup.
4. Dashboard/home.
5. Items/inventory.
