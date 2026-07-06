import 'package:sylvia_bond_provider/features/orders/data/model/models.dart';

abstract class OrdersService {
  Future<OrderListModel> getOrders({OrderQueryModel query = const OrderQueryModel()});

  Future<List<AssignedOrderSummaryModel>> getSummaries({OrderQueryModel query = const OrderQueryModel()});

  Future<List<OrderRejectReasonModel>> getRejectReasons();

  Future<OrderDetailsModel?> getOrderDetails(String id);

  Future<OrderActionResultModel?> runOrderAction({
    required String id,
    required OrderActionRequestModel request,
  });

  Future<List<OrderTimelineStepModel>> getTimeline(String id);

  Future<OrderChecklistModel?> getChecklist(String id);

  Future<OrderChecklistModel?> updateChecklist({required String id, required OrderChecklistModel request});

  List<OrderNotificationSectionModel> getNotificationSections();
}
