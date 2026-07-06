import 'dart:convert';

import 'package:http/http.dart';
import 'package:sylvia_bond_provider/core/api/api_result.dart';
import 'package:sylvia_bond_provider/features/orders/data/model/models.dart';
import 'package:sylvia_bond_provider/features/orders/data/repository/orders_repo.dart';
import 'package:sylvia_bond_provider/features/orders/domain/service/orders_service.dart';

class OrdersServiceImpl implements OrdersService {
  final OrdersRepo ordersRepo;

  const OrdersServiceImpl({required this.ordersRepo});

  @override
  Future<OrderListModel> getOrders({OrderQueryModel query = const OrderQueryModel()}) async {
    final ApiResult<Response> result = await ordersRepo.getOrders(query.toQueryParams());
    final Map<String, dynamic>? json = _decodeResult(result);
    if (json == null) return OrderListModel.empty();
    return OrderListModel.fromEnvelope(json);
  }

  @override
  Future<List<AssignedOrderSummaryModel>> getSummaries({
    OrderQueryModel query = const OrderQueryModel(),
  }) async {
    final ApiResult<Response> result = await ordersRepo.getSummary(query.toQueryParams());
    final Map<String, dynamic>? json = _decodeResult(result);
    if (json == null) return const <AssignedOrderSummaryModel>[];
    final dynamic data = json['data'];
    if (data is! Map<String, dynamic>) return const <AssignedOrderSummaryModel>[];
    return AssignedOrderSummaryModel.fromSummaryJson(data);
  }

  @override
  Future<List<OrderRejectReasonModel>> getRejectReasons() async {
    final ApiResult<Response> result = await ordersRepo.getRejectReasons();
    final Map<String, dynamic>? json = _decodeResult(result);
    if (json == null) return const <OrderRejectReasonModel>[];
    final dynamic data = json['data'];
    if (data is! List<dynamic>) return const <OrderRejectReasonModel>[];
    return data
        .whereType<Map<String, dynamic>>()
        .map(OrderRejectReasonModel.fromJson)
        .toList(growable: false);
  }

  @override
  Future<OrderDetailsModel?> getOrderDetails(String id) async {
    final ApiResult<Response> result = await ordersRepo.getOrderDetails(id);
    final Map<String, dynamic>? json = _decodeResult(result);
    if (json == null) return null;
    final dynamic data = json['data'];
    if (data is! Map<String, dynamic>) return null;
    return OrderDetailsModel.fromJson(data);
  }

  @override
  Future<OrderActionResultModel?> runOrderAction({
    required String id,
    required OrderActionRequestModel request,
  }) async {
    final ApiResult<Response> result = await ordersRepo.runOrderAction(id, request.toJson());
    final Map<String, dynamic>? json = _decodeResult(result);
    if (json == null) return null;
    final dynamic data = json['data'];
    if (data is! Map<String, dynamic>) return null;
    return OrderActionResultModel.fromJson(data);
  }

  @override
  Future<List<OrderTimelineStepModel>> getTimeline(String id) async {
    final ApiResult<Response> result = await ordersRepo.getTimeline(id);
    final Map<String, dynamic>? json = _decodeResult(result);
    if (json == null) return const <OrderTimelineStepModel>[];
    final dynamic data = json['data'];
    if (data is! List<dynamic>) return const <OrderTimelineStepModel>[];
    return data
        .whereType<Map<String, dynamic>>()
        .map(OrderTimelineStepModel.fromJson)
        .toList(growable: false);
  }

  @override
  Future<OrderChecklistModel?> getChecklist(String id) async {
    final ApiResult<Response> result = await ordersRepo.getChecklist(id);
    final Map<String, dynamic>? json = _decodeResult(result);
    if (json == null) return null;
    final dynamic data = json['data'];
    if (data is! Map<String, dynamic>) return null;
    return OrderChecklistModel.fromJson(data);
  }

  @override
  Future<OrderChecklistModel?> updateChecklist({
    required String id,
    required OrderChecklistModel request,
  }) async {
    final ApiResult<Response> result = await ordersRepo.updateChecklist(id, request.toJson());
    final Map<String, dynamic>? json = _decodeResult(result);
    if (json == null) return null;
    final dynamic data = json['data'];
    if (data is! Map<String, dynamic>) return null;
    return OrderChecklistModel.fromJson(data);
  }

  @override
  List<OrderNotificationSectionModel> getNotificationSections() => const <OrderNotificationSectionModel>[];

  Map<String, dynamic>? _decodeResult(ApiResult<Response> result) {
    if (result case Success<Response>(data: final Response response)) {
      final dynamic decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) return decoded;
    }
    return null;
  }
}
