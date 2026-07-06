# Checklist: payout-method-ui-api-bridge

> **Status:** 6/6 files done
> **Problem:** Payout method API layer exists, but `AddPayoutMethodForm` submit only validates and closes the route.
> **Correct pattern:** Widget owns form controllers. Controller owns saving state and calls `PayoutsService.createBankAccount`. Service serializes `BankAccountRequestModel`; repo posts to `Endpoints.providerPayoutBankAccounts`.

---

### ~~test/features/payouts/payouts_api_integration_test.dart~~ ✅
- [x] Add red controller test proving `PayoutsController.createBankAccount` calls service and updates selected method/data.

---

### ~~test/features/payouts/payouts_screen_test.dart~~ ✅
- [x] Add red widget test proving Add Payout Method submit posts to `Endpoints.providerPayoutBankAccounts` instead of only closing.

---

### ~~lib/features/payouts/presentation/controller/payouts_controller.dart~~ ✅
- [x] Add saving flag and `createBankAccount(BankAccountRequestModel request)`.

---

### ~~lib/features/payouts/presentation/widgets/forms/add_payout_method_form.dart~~ ✅
- [x] Collect required backend fields and call `PayoutsController.createBankAccount`.
- [x] Keep card option unavailable until backend card flow exists.

---

### ~~assets/languages/en.json / assets/languages/ar.json~~ ✅
- [x] Add missing labels for bank-name hint, account type, country/currency, and unavailable card payout.

---

### ~~docs / memory~~ ✅
- [x] Correct docs/reporting language: payout method endpoint is now UI-wired for bank accounts; card payout remains unsupported.
