import 'package:sylvia_bond_provider/features/orders/data/enum/assigned_order_status.dart';
import 'package:sylvia_bond_provider/features/orders/data/model/models.dart';
import 'package:sylvia_bond_provider/features/orders/domain/service/orders_service.dart';
import 'package:sylvia_bond_provider/features/orders/presentation/mixin/order_actions_mixin.dart';
import 'package:sylvia_bond_provider/features/orders/presentation/mixin/order_checklist_mixin.dart';
import 'package:sylvia_bond_provider/imports.dart';

class OrdersController extends GetxController
    with OrderActionsMixin, OrderChecklistMixin
    implements GetxService {
  static OrdersController get find => Get.find<OrdersController>();

  @override
  final OrdersService ordersService;

  OrdersController({required this.ordersService});

  AssignedOrderStatus _selectedStatus = AssignedOrderStatus.pending;
  AssignedOrderStatus get selectedStatus => _selectedStatus;

  bool _hasAppliedStatusFilter = false;
  bool get hasAppliedStatusFilter => _hasAppliedStatusFilter;

  List<AssignedOrderModel> _orders = const <AssignedOrderModel>[];
  List<AssignedOrderModel> get orders => _orders;

  List<AssignedOrderSummaryModel> _summaries = const <AssignedOrderSummaryModel>[];
  List<AssignedOrderSummaryModel> get summaries => _summaries;

  OrderDetailsModel? _selectedDetails;
  OrderDetailsModel? get selectedDetails => _selectedDetails;

  List<OrderTimelineStepModel> _selectedTimeline = const <OrderTimelineStepModel>[];
  List<OrderTimelineStepModel> get selectedTimeline => _selectedTimeline;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _hasLoaded = false;
  bool get hasLoaded => _hasLoaded;

  bool get isInitialLoading => _isLoading && !_hasLoaded;

  List<AssignedOrderModel> get visibleOrders => _hasAppliedStatusFilter ? filteredOrders : _orders;

  List<AssignedOrderModel> get filteredOrders => _selectedStatus == AssignedOrderStatus.all
      ? _orders
      : _orders.where((AssignedOrderModel order) => order.status == _selectedStatus).toList(growable: false);

  List<OrderNotificationSectionModel> get notificationSections => ordersService.getNotificationSections();

  @override
  void onInit() {
    super.onInit();
    loadOrders();
  }

  Future<void> loadOrders({OrderQueryModel query = const OrderQueryModel()}) async {
    _isLoading = true;
    update();
    try {
      final OrderListModel orderList = await ordersService.getOrders(query: query);
      final List<AssignedOrderSummaryModel> summaries = await ordersService.getSummaries(query: query);

      _orders = orderList.items;
      _summaries = summaries;
    } finally {
      _hasLoaded = true;
      _isLoading = false;
      update();
    }
  }

  void selectStatus(AssignedOrderStatus status) {
    if (_selectedStatus == status && _hasAppliedStatusFilter) {
      return;
    }

    _selectedStatus = status;
    _hasAppliedStatusFilter = true;
    update();
  }

  Future<void> processOrder(String idKey) async {
    await acceptOrder(idKey);
  }

  OrderDetailsModel? orderDetails(String idKey) {
    if (_selectedDetails != null && (_selectedDetails!.id == idKey || _selectedDetails!.idKey == idKey)) {
      return _selectedDetails!;
    }
    return null;
  }

  Future<OrderDetailsModel?> loadOrderDetails(String id) async {
    final OrderDetailsModel? details = await ordersService.getOrderDetails(id);
    if (details == null) {
      _selectedDetails = null;
      _selectedTimeline = const <OrderTimelineStepModel>[];
      update();
      return null;
    }

    final List<OrderTimelineStepModel> timeline = await ordersService.getTimeline(id);
    _selectedTimeline = timeline;
    _selectedDetails = timeline.isEmpty ? details : details.copyWith(timeline: timeline);
    update();
    return _selectedDetails;
  }

  Future<void> updateOrderStatus({required String idKey, required AssignedOrderStatus status}) async {
    await runOrderActionForOrder(
      idKey: idKey,
      request: OrderActionRequestModel(
        action: 'UPDATE_STATUS',
        status: status,
        note: 'Order status updated.',
        notifyCustomer: true,
      ),
    );
  }

  @override
  String apiIdForOrder(String idKey) {
    if (_selectedDetails != null && (_selectedDetails!.idKey == idKey || _selectedDetails!.id == idKey)) {
      return _selectedDetails!.id.isNotEmpty ? _selectedDetails!.id : idKey;
    }

    final AssignedOrderModel? currentOrder = _orders.firstWhereOrNull(
      (AssignedOrderModel order) => order.idKey == idKey || order.id == idKey,
    );
    return currentOrder?.id.isNotEmpty == true ? currentOrder!.id : idKey;
  }

  @override
  void applyOrderActionResult(OrderActionResultModel result) {
    _orders = _orders
        .map((AssignedOrderModel order) {
          if (order.id != result.id && order.idKey != result.orderNumber) return order;
          return order.copyWith(status: result.status, rawStatus: result.rawStatus);
        })
        .toList(growable: false);
    if (_selectedDetails?.id == result.id || _selectedDetails?.idKey == result.orderNumber) {
      _selectedDetails = _selectedDetails!.copyWith(status: result.status, rawStatus: result.rawStatus);
    }
  }
}
