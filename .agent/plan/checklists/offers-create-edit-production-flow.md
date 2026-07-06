# Checklist: offers-create-edit-production-flow

> **Status:** 5/5 steps done
> **Pattern:** backend-backed offers create/detail/edit with inventory lookup item selection
> **Correct pattern:** widget form state -> `OffersController` -> `OffersService` -> `OffersRepo` -> `ApiClient`; inventory lookup via `ItemsController`

---

### Tests First
- [x] Add failing widget/source tests for real create offer item/title/date submit path.
- [x] Verify red against current local-only create route.

---

### Create Offer Production Flow
- [x] Replace static offer item card with inventory lookup picker.
- [x] Add required title field.
- [x] Add start/end date picker fields with start date validation.
- [x] Submit through `OffersController.createOffer`.

---

### Offer Detail/Edit/Delete
- [x] Add detail route for offer cards.
- [x] Wire delete/status actions.
- [x] Wire full edit/update form.

---

### Verification
- [x] Run focused offers tests.
- [x] Run `fvm flutter analyze`.
- [x] Run `code-review-graph build`.
- [x] Update docs/decisions/handoff.
