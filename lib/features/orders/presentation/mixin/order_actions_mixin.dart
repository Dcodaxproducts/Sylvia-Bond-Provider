import 'package:sylvia_bond_provider/features/orders/data/enum/assigned_order_status.dart';
import 'package:sylvia_bond_provider/features/orders/data/model/models.dart';
import 'package:sylvia_bond_provider/features/orders/domain/service/orders_service.dart';
import 'package:sylvia_bond_provider/imports.dart';

mixin OrderActionsMixin on GetxController {
  OrdersService get ordersService;

  String apiIdForOrder(String idKey);

  void applyOrderActionResult(OrderActionResultModel result);

  List<OrderRejectReasonModel> _rejectReasons = const <OrderRejectReasonModel>[];
  List<OrderRejectReasonModel> get rejectReasons => _rejectReasons;

  bool _isLoadingRejectReasons = false;
  bool get isLoadingRejectReasons => _isLoadingRejectReasons;

  bool _isRunningOrderAction = false;
  bool get isRunningOrderAction => _isRunningOrderAction;

  Future<List<OrderRejectReasonModel>> loadRejectReasons({bool force = false}) async {
    if (_rejectReasons.isNotEmpty && !force) {
      return _rejectReasons;
    }

    _isLoadingRejectReasons = true;
    update();

    _rejectReasons = await ordersService.getRejectReasons();
    _isLoadingRejectReasons = false;
    update();
    return _rejectReasons;
  }

  Future<bool> acceptOrder(String idKey) async {
    return runOrderActionForOrder(
      idKey: idKey,
      request: const OrderActionRequestModel(
        action: 'ACCEPT',
        comment: 'Order accepted.',
        notifyCustomer: true,
      ),
    );
  }

  Future<bool> rejectOrder({
    required String idKey,
    required OrderRejectReasonModel reason,
    String? comment,
  }) async {
    return runOrderActionForOrder(
      idKey: idKey,
      request: OrderActionRequestModel(
        action: 'REJECT',
        reason: reason.key,
        comment: (comment == null || comment.trim().isEmpty) ? reason.label : comment.trim(),
        notifyCustomer: true,
      ),
    );
  }

  Future<bool> fulfillOrder({
    required String idKey,
    required AssignedOrderStatus status,
    String? note,
    String? carrier,
    String? trackingNumber,
    String? estimatedDeliveryAt,
    String? dispatchAt,
    bool notifyCustomer = true,
  }) async {
    return runOrderActionForOrder(
      idKey: idKey,
      request: OrderActionRequestModel(
        action: 'FULFILL',
        status: status,
        note: note,
        carrier: carrier,
        trackingNumber: trackingNumber,
        estimatedDeliveryAt: estimatedDeliveryAt,
        dispatchAt: dispatchAt,
        notifyCustomer: notifyCustomer,
      ),
    );
  }

  Future<bool> runOrderActionForOrder({
    required String idKey,
    required OrderActionRequestModel request,
  }) async {
    _isRunningOrderAction = true;
    update();

    final OrderActionResultModel? result = await ordersService.runOrderAction(
      id: apiIdForOrder(idKey),
      request: request,
    );

    _isRunningOrderAction = false;
    if (result == null) {
      update();
      return false;
    }

    applyOrderActionResult(result);
    update();
    return true;
  }
}
