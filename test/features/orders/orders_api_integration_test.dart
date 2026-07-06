import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart';
import 'package:sylvia_bond_provider/core/api/api_client.dart';
import 'package:sylvia_bond_provider/core/api/api_result.dart';
import 'package:sylvia_bond_provider/core/utils/endpoints.dart';
import 'package:sylvia_bond_provider/features/orders/data/enum/assigned_order_status.dart';
import 'package:sylvia_bond_provider/features/orders/data/model/models.dart';
import 'package:sylvia_bond_provider/features/orders/data/repository/orders_repo.dart';
import 'package:sylvia_bond_provider/features/orders/data/repository/orders_repo_impl.dart';
import 'package:sylvia_bond_provider/features/orders/domain/service/orders_service.dart';
import 'package:sylvia_bond_provider/features/orders/domain/service/orders_service_impl.dart';
import 'package:sylvia_bond_provider/features/orders/presentation/controller/orders_controller.dart';

import '../../fixtures/provider_sample_data.dart';

void main() {
  group('orders API integration', () {
    test('status metadata covers provider order statuses and request serialization', () {
      expect(AssignedOrderStatus.values.map((AssignedOrderStatus status) => status.apiValue), <String>[
        'ALL',
        'PENDING',
        'ACCEPTED',
        'PROCESSING',
        'PACKED',
        'READY_TO_FULFILL',
        'SHIPPED',
        'OUT_FOR_DELIVERY',
        'DELIVERED',
        'COMPLETED',
        'CANCELLED',
        'REJECTED',
        'REFUND_REQUESTED',
        'REFUND_PROCESSING',
        'REFUNDED',
        'REFUND_REJECTED',
      ]);

      expect(const OrderQueryModel(status: AssignedOrderStatus.all).toQueryParams()['status'], 'ALL');
      expect(
        const OrderActionRequestModel(
          action: 'UPDATE_STATUS',
          status: AssignedOrderStatus.readyToFulfill,
        ).toJson()['status'],
        'READY_FOR_PICKUP',
      );

      final AssignedOrderModel refundOrder = AssignedOrderModel.fromJson(<String, dynamic>{
        'id': 'provider-order-refund',
        'orderNumber': 'ORD-REFUND',
        'status': 'REFUND_PROCESSING',
        'itemPreview': <Map<String, dynamic>>[],
        'itemCount': 1,
        'totalPayout': 10,
        'currency': 'PKR',
      });
      expect(refundOrder.status, AssignedOrderStatus.refundProcessing);
      expect(refundOrder.rawStatus, 'REFUND_PROCESSING');
    });

    test('order action and checklist models serialize production actions', () {
      expect(
        const OrderActionRequestModel(
          action: 'REJECT',
          reason: 'OUT_OF_STOCK',
          comment: 'Item is unavailable.',
          notifyCustomer: true,
        ).toJson(),
        <String, dynamic>{
          'action': 'REJECT',
          'reason': 'OUT_OF_STOCK',
          'comment': 'Item is unavailable.',
          'notifyCustomer': true,
        },
      );
      expect(
        const OrderActionRequestModel(
          action: 'FULFILL',
          status: AssignedOrderStatus.shipped,
          carrier: 'FedEx',
          trackingNumber: 'FDX-123456',
          estimatedDeliveryAt: '2026-10-26T10:00:00.000Z',
          dispatchAt: '2026-10-25T10:00:00.000Z',
          notifyCustomer: true,
        ).toJson(),
        <String, dynamic>{
          'action': 'FULFILL',
          'status': 'SHIPPED',
          'carrier': 'FedEx',
          'trackingNumber': 'FDX-123456',
          'estimatedDeliveryAt': '2026-10-26T10:00:00.000Z',
          'dispatchAt': '2026-10-25T10:00:00.000Z',
          'notifyCustomer': true,
        },
      );

      final OrderChecklistModel checklist = const OrderChecklistModel(
        itemsPacked: false,
        giftMessageAttached: true,
        addressVerified: true,
        customerContactChecked: false,
        readyForCourier: false,
      ).copyWith(itemsPacked: true);
      expect(checklist.toJson()['itemsPacked'], isTrue);
      expect(checklist.toJson()['giftMessageAttached'], isTrue);
    });

    test('repo calls provider order endpoints with primitive maps only', () async {
      final _RecordingApiClient apiClient = _RecordingApiClient();
      final OrdersRepo repo = OrdersRepoImpl(apiClient: apiClient);

      await repo.getOrders(<String, String>{'limit': '20', 'status': 'PENDING'});
      await repo.getSummary(<String, String>{'fromDate': '2026-10-01T00:00:00.000Z'});
      await repo.getRejectReasons();
      await repo.getOrderDetails('provider-order-1');
      await repo.runOrderAction('provider-order-1', <String, dynamic>{'action': 'UPDATE_STATUS'});
      await repo.getTimeline('provider-order-1');
      await repo.getChecklist('provider-order-1');
      await repo.updateChecklist('provider-order-1', <String, dynamic>{'itemsPacked': true});

      expect(apiClient.getRequests, <_GetRequest>[
        const _GetRequest(Endpoints.providerOrders, <String, String>{'limit': '20', 'status': 'PENDING'}),
        const _GetRequest(Endpoints.providerOrdersSummary, <String, String>{
          'fromDate': '2026-10-01T00:00:00.000Z',
        }),
        const _GetRequest(Endpoints.providerOrdersRejectReasons, null),
        const _GetRequest('${Endpoints.providerOrders}/provider-order-1', null),
        const _GetRequest('${Endpoints.providerOrders}/provider-order-1/timeline', null),
        const _GetRequest('${Endpoints.providerOrders}/provider-order-1/checklist', null),
      ]);
      expect(apiClient.postRequests, <_BodyRequest>[
        const _BodyRequest('${Endpoints.providerOrders}/provider-order-1/action', <String, dynamic>{
          'action': 'UPDATE_STATUS',
        }),
      ]);
      expect(apiClient.patchRequests, <_BodyRequest>[
        const _BodyRequest('${Endpoints.providerOrders}/provider-order-1/checklist', <String, dynamic>{
          'itemsPacked': true,
        }),
      ]);
    });

    test('service parses provider order envelopes', () async {
      final _StubOrdersRepo repo = _StubOrdersRepo(
        ordersResult: Success<Response>(Response(_ordersEnvelope(), 200)),
        summaryResult: Success<Response>(Response(_summaryEnvelope(), 200)),
        rejectReasonsResult: Success<Response>(Response(_rejectReasonsEnvelope(), 200)),
        detailsResult: Success<Response>(Response(_detailsEnvelope(status: 'PACKED'), 200)),
        actionResult: Success<Response>(Response(_actionEnvelope(status: 'PROCESSING'), 200)),
        timelineResult: Success<Response>(Response(_timelineEnvelope(), 200)),
        checklistResult: Success<Response>(Response(_checklistEnvelope(itemsPacked: false), 200)),
        updateChecklistResult: Success<Response>(Response(_checklistEnvelope(itemsPacked: true), 200)),
      );
      final OrdersService service = OrdersServiceImpl(ordersRepo: repo);

      final OrderListModel orders = await service.getOrders(
        query: const OrderQueryModel(limit: 20, status: AssignedOrderStatus.pending),
      );
      final List<AssignedOrderSummaryModel> summaries = await service.getSummaries();
      final List<OrderRejectReasonModel> rejectReasons = await service.getRejectReasons();
      final OrderDetailsModel? details = await service.getOrderDetails('provider-order-1');
      final OrderActionResultModel? action = await service.runOrderAction(
        id: 'provider-order-1',
        request: const OrderActionRequestModel(
          action: 'UPDATE_STATUS',
          status: AssignedOrderStatus.processing,
          note: 'Order is being prepared.',
          notifyCustomer: true,
        ),
      );
      final List<OrderTimelineStepModel> timeline = await service.getTimeline('provider-order-1');
      final OrderChecklistModel? checklist = await service.getChecklist('provider-order-1');
      final OrderChecklistModel? updatedChecklist = await service.updateChecklist(
        id: 'provider-order-1',
        request: const OrderChecklistModel(itemsPacked: true),
      );

      expect(repo.orderQueries.single, <String, String>{'limit': '20', 'status': 'PENDING'});
      expect(repo.actionBodies.single['status'], 'PROCESSING');
      expect(orders.items.single.idKey, 'ORD-10293');
      expect(orders.items.single.id, 'provider-order-1');
      expect(orders.items.single.status, AssignedOrderStatus.pending);
      expect(orders.total, 1);
      expect(summaries.map((AssignedOrderSummaryModel summary) => summary.valueKey), <String>[
        '24 Orders',
        'PKR 1,240.50',
      ]);
      expect(rejectReasons.first.key, 'OUT_OF_STOCK');
      expect(details?.status, AssignedOrderStatus.packed);
      expect(details?.rawStatus, 'PACKED');
      expect(action?.status, AssignedOrderStatus.processing);
      expect(timeline.length, 2);
      expect(checklist?.itemsPacked, isFalse);
      expect(updatedChecklist?.itemsPacked, isTrue);
    });

    test('controller loads and mutates orders without raw API handling', () async {
      final _FakeOrdersService service = _FakeOrdersService();
      final OrdersController controller = OrdersController(ordersService: service);

      expect(controller.orders, isEmpty);
      expect(controller.hasLoaded, isFalse);

      final Future<void> pendingLoad = controller.loadOrders();
      expect(controller.isLoading, isTrue);
      expect(controller.isInitialLoading, isTrue);
      await pendingLoad;
      expect(controller.isLoading, isFalse);
      expect(controller.hasLoaded, isTrue);
      expect(controller.isInitialLoading, isFalse);
      expect(controller.orders.map((AssignedOrderModel order) => order.id), <String>['provider-order-1']);
      expect(controller.summaries.map((AssignedOrderSummaryModel summary) => summary.valueKey), <String>[
        '24 Orders',
        'PKR 1,240.50',
      ]);

      final OrderDetailsModel? details = await controller.loadOrderDetails('provider-order-1');
      expect(details?.id, 'provider-order-1');
      expect(controller.selectedDetails?.id, 'provider-order-1');

      await controller.updateOrderStatus(idKey: 'provider-order-1', status: AssignedOrderStatus.processing);
      expect(controller.orders.single.status, AssignedOrderStatus.processing);
      expect(service.actions.single.status, AssignedOrderStatus.processing);

      final OrderChecklistModel? checklist = await controller.loadChecklist('provider-order-1');
      expect(checklist?.itemsPacked, isFalse);

      final OrderChecklistModel? updatedChecklist = await controller.updateChecklist(
        id: 'provider-order-1',
        request: const OrderChecklistModel(itemsPacked: true),
      );
      expect(updatedChecklist?.itemsPacked, isTrue);
      expect(controller.selectedChecklist?.itemsPacked, isTrue);
    });
  });
}

String _ordersEnvelope() {
  return jsonEncode(<String, dynamic>{
    'success': true,
    'data': <Map<String, dynamic>>[
      <String, dynamic>{
        'id': 'provider-order-1',
        'orderId': 'order-1',
        'orderNumber': 'ORD-10293',
        'status': 'PENDING',
        'itemPreview': <Map<String, dynamic>>[
          <String, dynamic>{'name': 'Premium Sneakers', 'imageUrl': 'https://cdn.example.com/sneaker.png'},
        ],
        'itemCount': 3,
        'totalPayout': 142,
        'currency': 'PKR',
        'createdAt': '2026-10-24T10:45:00.000Z',
        'receivedAgoText': '5m ago',
      },
    ],
    'meta': <String, dynamic>{'page': 1, 'limit': 20, 'total': 1, 'totalPages': 1},
  });
}

String _summaryEnvelope() {
  return jsonEncode(<String, dynamic>{
    'success': true,
    'data': <String, dynamic>{'todayOrderCount': 24, 'todayRevenue': 1240.5, 'currency': 'PKR'},
  });
}

String _rejectReasonsEnvelope() {
  return jsonEncode(<String, dynamic>{
    'success': true,
    'data': <Map<String, dynamic>>[
      <String, dynamic>{'key': 'OUT_OF_STOCK', 'label': 'Out of Stock'},
      <String, dynamic>{'key': 'OTHER', 'label': 'Other'},
    ],
  });
}

String _detailsEnvelope({required String status}) {
  return jsonEncode(<String, dynamic>{
    'success': true,
    'data': <String, dynamic>{
      'id': 'provider-order-1',
      'orderId': 'order-1',
      'orderNumber': 'ORD-10293',
      'status': status,
      'customer': <String, dynamic>{'name': 'Sarah Jenkins', 'phone': '+15551234567'},
      'itemPreview': <Map<String, dynamic>>[
        <String, dynamic>{'name': 'Premium Sneakers', 'imageUrl': 'https://cdn.example.com/sneaker.png'},
      ],
      'items': <Map<String, dynamic>>[
        <String, dynamic>{'name': 'Premium Sneakers', 'quantity': 1, 'amount': 142, 'currency': 'PKR'},
      ],
      'subtotal': 142,
      'shipping': 0,
      'total': 142,
      'currency': 'PKR',
      'createdAt': '2026-10-24T10:45:00.000Z',
    },
  });
}

String _actionEnvelope({required String status}) {
  return jsonEncode(<String, dynamic>{
    'success': true,
    'data': <String, dynamic>{
      'id': 'provider-order-1',
      'status': status,
      'orderId': 'order-1',
      'orderNumber': 'ORD-10293',
    },
  });
}

String _timelineEnvelope() {
  return jsonEncode(<String, dynamic>{
    'success': true,
    'data': <Map<String, dynamic>>[
      <String, dynamic>{'title': 'Ordered', 'description': 'Order received.', 'completed': true},
      <String, dynamic>{'title': 'Packed', 'description': 'Package ready.', 'active': true},
    ],
  });
}

String _checklistEnvelope({required bool itemsPacked}) {
  return jsonEncode(<String, dynamic>{
    'success': true,
    'data': <String, dynamic>{
      'itemsPacked': itemsPacked,
      'giftMessageAttached': true,
      'addressVerified': true,
      'customerContactChecked': false,
      'readyForCourier': false,
    },
  });
}

class _RecordingApiClient implements ApiClient {
  final List<_GetRequest> getRequests = <_GetRequest>[];
  final List<_BodyRequest> postRequests = <_BodyRequest>[];
  final List<_BodyRequest> patchRequests = <_BodyRequest>[];

  @override
  String? token;

  @override
  Future<void> cancelRequest() async {}

  @override
  Future<ApiResult<Response>> delete(String url, {Map<String, String>? headers}) async {
    return Success<Response>(Response('{"success":true}', 200));
  }

  @override
  Future<ApiResult<Response>> get(
    String uri, {
    Map<String, String>? headers,
    Map<String, String>? queryParams,
  }) async {
    getRequests.add(_GetRequest(uri, queryParams));
    return Success<Response>(Response('{"success":true,"data":[]}', 200));
  }

  @override
  Future<ApiResult<Response>> patch(
    String url,
    Map<String, dynamic> body, {
    Map<String, String>? headers,
  }) async {
    patchRequests.add(_BodyRequest(url, body));
    return Success<Response>(Response('{"success":true,"data":{}}', 200));
  }

  @override
  Future<ApiResult<Response>> post(
    String url,
    Map<String, dynamic> body, {
    Map<String, String>? headers,
  }) async {
    postRequests.add(_BodyRequest(url, body));
    return Success<Response>(Response('{"success":true,"data":{}}', 200));
  }

  @override
  Future<ApiResult<Response>> put(String url, Map<String, dynamic> body, {Map<String, String>? headers}) {
    return Future<ApiResult<Response>>.value(Success<Response>(Response('{}', 200)));
  }

  @override
  void updateHeader(String token, String languageCode) {}
}

class _StubOrdersRepo implements OrdersRepo {
  final ApiResult<Response> ordersResult;
  final ApiResult<Response> summaryResult;
  final ApiResult<Response> rejectReasonsResult;
  final ApiResult<Response> detailsResult;
  final ApiResult<Response> actionResult;
  final ApiResult<Response> timelineResult;
  final ApiResult<Response> checklistResult;
  final ApiResult<Response> updateChecklistResult;
  final List<Map<String, String>> orderQueries = <Map<String, String>>[];
  final List<Map<String, dynamic>> actionBodies = <Map<String, dynamic>>[];

  _StubOrdersRepo({
    required this.ordersResult,
    required this.summaryResult,
    required this.rejectReasonsResult,
    required this.detailsResult,
    required this.actionResult,
    required this.timelineResult,
    required this.checklistResult,
    required this.updateChecklistResult,
  });

  @override
  Future<ApiResult<Response>> getOrders(Map<String, String> queryParams) async {
    orderQueries.add(queryParams);
    return ordersResult;
  }

  @override
  Future<ApiResult<Response>> getSummary(Map<String, String> queryParams) async => summaryResult;

  @override
  Future<ApiResult<Response>> getRejectReasons() async => rejectReasonsResult;

  @override
  Future<ApiResult<Response>> getOrderDetails(String id) async => detailsResult;

  @override
  Future<ApiResult<Response>> runOrderAction(String id, Map<String, dynamic> body) async {
    actionBodies.add(body);
    return actionResult;
  }

  @override
  Future<ApiResult<Response>> getTimeline(String id) async => timelineResult;

  @override
  Future<ApiResult<Response>> getChecklist(String id) async => checklistResult;

  @override
  Future<ApiResult<Response>> updateChecklist(String id, Map<String, dynamic> body) async =>
      updateChecklistResult;
}

class _FakeOrdersService implements OrdersService {
  final List<OrderActionRequestModel> actions = <OrderActionRequestModel>[];
  OrderChecklistModel checklist = const OrderChecklistModel(itemsPacked: false);

  @override
  Future<OrderListModel> getOrders({OrderQueryModel query = const OrderQueryModel()}) async {
    return OrderListModel.fromItems(<AssignedOrderModel>[
      AssignedOrdersData.orders.first.copyWith(id: 'provider-order-1', status: AssignedOrderStatus.pending),
    ]);
  }

  @override
  Future<List<AssignedOrderSummaryModel>> getSummaries({
    OrderQueryModel query = const OrderQueryModel(),
  }) async {
    return const <AssignedOrderSummaryModel>[
      AssignedOrderSummaryModel(titleKey: 'todays_volume', valueKey: '24 Orders'),
      AssignedOrderSummaryModel(titleKey: 'revenue', valueKey: 'PKR 1,240.50'),
    ];
  }

  @override
  Future<List<OrderRejectReasonModel>> getRejectReasons() async => const <OrderRejectReasonModel>[];

  @override
  Future<OrderDetailsModel?> getOrderDetails(String id) async {
    return OrderDetailsData.detailsFor('ORD-10293').copyWith(id: id, status: AssignedOrderStatus.pending);
  }

  @override
  Future<OrderActionResultModel?> runOrderAction({
    required String id,
    required OrderActionRequestModel request,
  }) async {
    actions.add(request);
    return OrderActionResultModel(
      id: id,
      orderNumber: 'ORD-10293',
      rawStatus: request.status?.apiValue ?? 'PROCESSING',
      status: request.status ?? AssignedOrderStatus.processing,
    );
  }

  @override
  Future<List<OrderTimelineStepModel>> getTimeline(String id) async => OrderDetailsData.timeline;

  @override
  Future<OrderChecklistModel?> getChecklist(String id) async => checklist;

  @override
  Future<OrderChecklistModel?> updateChecklist({
    required String id,
    required OrderChecklistModel request,
  }) async {
    checklist = request;
    return checklist;
  }

  @override
  List<OrderNotificationSectionModel> getNotificationSections() => OrderNotificationsData.sections;
}

class _GetRequest {
  final String uri;
  final Map<String, String>? queryParams;

  const _GetRequest(this.uri, this.queryParams);

  @override
  bool operator ==(Object other) =>
      other is _GetRequest && other.uri == uri && mapEquals<String, String>(other.queryParams, queryParams);

  @override
  int get hashCode => Object.hash(uri, queryParams);

  @override
  String toString() => 'GET $uri $queryParams';
}

class _BodyRequest {
  final String uri;
  final Map<String, dynamic> body;

  const _BodyRequest(this.uri, this.body);

  @override
  bool operator ==(Object other) =>
      other is _BodyRequest && other.uri == uri && mapEquals<String, dynamic>(other.body, body);

  @override
  int get hashCode => Object.hash(uri, body);

  @override
  String toString() => '$uri $body';
}
