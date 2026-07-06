# Checklist: order-payment-sending-gift-integration

> **Status:** 18/18 files done
> **Pattern:** `Controller -> Service -> Repository -> ApiClient`
> **Correct pattern:** Reuse feature ownership: cart remains in gifts; order history in order; money-gift sending in payments.

---

### lib/core/utils/endpoints.dart
- [x] Add order list/details and money-gift/payment endpoint constants.

### lib/core/helper/get_di.dart
- [x] Register `OrderBinding` and `PaymentBinding` with `Get.lazyPut`.

### Order API stack

### lib/features/order/data/model/order_model.dart
- [x] Add order list/detail models with recipient, item, and summary parsing from envelope shapes.

### lib/features/order/data/repository/order_repo.dart + order_repo_impl.dart
- [x] Add thin API methods for `/api/v1/customer/orders` and `/api/v1/customer/orders/{id}` with query params support.

### lib/features/order/domain/service/order_service.dart + order_service_impl.dart
- [x] Parse API envelopes to plain `OrderModel`/list and status helpers.

### lib/features/order/domain/binding/order_binding.dart
- [x] Register order repo/service/controller.

### lib/features/order/presentation/controller/order_controller.dart
- [x] Add loading/error/list state, type filter state, search filter, and reload logic.

### lib/features/order/presentation/view/order_history.dart
- [x] Replace static list with API-backed list by type and search with pull-to-refresh.

### lib/features/order/presentation/widget/order_card.dart
- [x] Convert to model-driven row (amount, recipient, status label/time/date) from `OrderModel`.

### Wallet/API-facing integration

### lib/features/wallet/presentation/view/wallet_screen.dart
- [x] Replace hardcoded recent history with live `OrderController` data (latest items).

### Send-gift order section integration

### lib/features/gifts/presentation/view/send_gift_screen.dart
- [x] Replace static order history sample cards with live `OrderController` driven cards.

### Payment-as-gift API stack

### lib/features/payments/data/model/payment_models.dart
- [x] Add money-gift request/response models and payment method enum + helper parsing models.

### lib/features/payments/data/repository/payment_repo.dart + payment_repo_impl.dart
- [x] Add money-gift create/list/detail methods and payment intent endpoints.

### lib/features/payments/domain/service/payment_service.dart + payment_service_impl.dart
- [x] Parse money-gift list and expose send operation.

### lib/features/payments/domain/binding/payment_binding.dart
- [x] Register payment repo/service/controller.

### lib/features/payments/presentation/controller/payment_controller.dart
- [x] Add draft state, recipient selection, create-money-gift flow, list loaders.

### lib/features/payments/presentation/view/send_money_screen.dart
- [x] Replace static amount/message view with API draft capture and recipient flow navigation.

### lib/features/payments/presentation/view/payment_recipient_screen.dart
- [x] Replace dummy contacts with ContactController-backed contact list + draft assignment.

### lib/features/payments/presentation/view/payment_order_screen.dart
- [x] Replace static summary with draft values and create call.

### lib/features/payments/presentation/view/payment_success_screen.dart
- [x] Make success screen display actual created gift summary.

### Route ownership cleanup

### lib/features/gifts/presentation/view/select_payment_type_screen.dart
- [x] Route payment-type send-money to `features/payments` screen.

### Verification
- [x] `dart format --page-width 110` on changed Dart files.
- [x] `dart analyze`.
- [x] Add API docs for order and payment endpoints under `docs/api/`.
