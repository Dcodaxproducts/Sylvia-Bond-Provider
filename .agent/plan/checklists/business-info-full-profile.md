# Checklist: business-info-full-profile

> **Status:** 5/5 steps done
> **Pattern:** full provider business profile editor with form-owned state and BusinessInfo-owned API submit
> **Correct pattern:** widget form state -> `BusinessInfoController` -> `BusinessInfoService` -> `BusinessInfoRepo` -> `ApiClient`; category lookup via `CategoryController`

---

### Tests First
- [x] Add failing widget/source tests for full Business Info editor and edited PATCH request body.
- [x] Verify red against current small/stale form.

---

### Form Ownership
- [x] Keep `BusinessInfoScreen` as route scaffold with fixed app bar.
- [x] Move save submission to form-owned controllers/notifiers via `BusinessInfoFormState`.
- [x] Ensure `BusinessInfoController` keeps plain state only.

---

### Full Provider Profile Fields
- [x] Add general profile/contact fields: business name, legal name, tax id, email, phone, website, service area, headquarters.
- [x] Add provider business category dropdown using `CategoryController`.
- [x] Add store address fields: line 1, city, state, country, postal code.
- [x] Add business hours editor.
- [x] Add fulfillment methods selector plus auto-accept toggle.

---

### Submit
- [x] Build `BusinessInfoRequestModel` from edited widget state.
- [x] Submit through `BusinessInfoController.updateBusinessInfo`.
- [x] Exclude response-only approval/status/verification fields.

---

### Verification
- [x] Run focused Business Info tests.
- [x] Run related Settings route tests.
- [x] Run `fvm flutter analyze`.
- [x] Run `git diff --check`.
- [x] Run `code-review-graph build`.
- [x] Update docs/decisions/handoff.
