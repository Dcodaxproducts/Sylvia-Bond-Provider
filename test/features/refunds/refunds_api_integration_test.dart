import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart';
import 'package:sylvia_bond_provider/core/api/api_client.dart';
import 'package:sylvia_bond_provider/core/api/api_result.dart';
import 'package:sylvia_bond_provider/core/utils/endpoints.dart';
import 'package:sylvia_bond_provider/features/refunds/data/enum/refund_action.dart';
import 'package:sylvia_bond_provider/features/refunds/data/enum/refund_reject_reason.dart';
import 'package:sylvia_bond_provider/features/refunds/data/enum/refund_status.dart';
import 'package:sylvia_bond_provider/features/refunds/data/model/models.dart';
import 'package:sylvia_bond_provider/features/refunds/data/repository/refunds_repo.dart';
import 'package:sylvia_bond_provider/features/refunds/data/repository/refunds_repo_impl.dart';
import 'package:sylvia_bond_provider/features/refunds/domain/service/refunds_service.dart';
import 'package:sylvia_bond_provider/features/refunds/domain/service/refunds_service_impl.dart';
import 'package:sylvia_bond_provider/features/refunds/presentation/controller/refunds_controller.dart';

void main() {
  group('refunds API integration', () {
    test('repo calls provider refund endpoints with primitive params and body maps', () async {
      final _RecordingApiClient apiClient = _RecordingApiClient();
      final RefundsRepo repo = RefundsRepoImpl(apiClient: apiClient);

      await repo.getRefundRequests(<String, String>{'limit': '10', 'status': 'REQUESTED'});
      await repo.getSummary();
      await repo.getRejectReasons();
      await repo.getRefundRequest('refund_1');
      await repo.runRefundAction('refund_1', <String, dynamic>{
        'action': 'APPROVE',
        'refundAmount': 45,
        'notifyCustomer': true,
      });

      expect(apiClient.getRequests, <_GetRequest>[
        const _GetRequest(Endpoints.providerRefundRequests, <String, String>{
          'limit': '10',
          'status': 'REQUESTED',
        }),
        const _GetRequest(Endpoints.providerRefundRequestsSummary, null),
        const _GetRequest(Endpoints.providerRefundRequestsRejectReasons, null),
        const _GetRequest('${Endpoints.providerRefundRequests}/refund_1', null),
      ]);
      expect(apiClient.postRequests, <_PostRequest>[
        const _PostRequest('${Endpoints.providerRefundRequests}/refund_1/action', <String, dynamic>{
          'action': 'APPROVE',
          'refundAmount': 45,
          'notifyCustomer': true,
        }),
      ]);
    });

    test('service parses refund envelopes and starts independent reads in parallel', () async {
      final _ParallelRefundsRepo repo = _ParallelRefundsRepo(
        listResult: Success<Response>(Response(_refundListEnvelope(), 200)),
        summaryResult: Success<Response>(Response(_refundSummaryEnvelope(), 200)),
        rejectReasonsResult: Success<Response>(Response(_rejectReasonsEnvelope(), 200)),
        detailResult: Success<Response>(Response(_refundDetailEnvelope(), 200)),
        actionResult: Success<Response>(Response(_approvedRefundEnvelope(), 200)),
      );
      final RefundsService service = RefundsServiceImpl(refundsRepo: repo);

      final Future<RefundsData> pendingData = service.getRefundsData(
        query: const RefundQueryModel(limit: 20, status: RefundStatus.requested, search: '88417'),
      );
      await Future<void>.delayed(Duration.zero);

      expect(repo.startedCalls, <String>['list', 'summary', 'reasons']);

      repo.completeInitialReads();
      final RefundsData data = await pendingData;

      expect(repo.listQueries.single, <String, String>{
        'limit': '20',
        'status': 'REQUESTED',
        'search': '88417',
      });
      expect(data.requests.single.id, 'refund_1');
      expect(data.requests.single.orderNumber, '88417');
      expect(data.requests.single.status, RefundStatus.requested);
      expect(data.requests.single.amountText, 'PKR 45.00');
      expect(data.summary.totalRequests, 6);
      expect(data.summary.requestedRequests, 2);
      expect(data.rejectReasons.first.reason, RefundRejectReason.itemDeliveredAsDescribed);

      repo.completeDetailReads();
      final RefundRequestModel? detail = await service.getRefundRequest('refund_1');
      final RefundRequestModel? approved = await service.runRefundAction(
        id: 'refund_1',
        request: const RefundActionRequestModel(
          action: RefundAction.approve,
          refundAmount: 45,
          notifyCustomer: true,
        ),
      );

      expect(detail?.customer.email, 'jane.cooper@example.com');
      expect(approved?.status, RefundStatus.approved);
      expect(repo.actionBodies.single, <String, dynamic>{
        'action': 'APPROVE',
        'refundAmount': 45.0,
        'notifyCustomer': true,
      });
    });

    test('controller owns refund filters, detail loading, and approve or reject actions', () async {
      final _FakeRefundsService service = _FakeRefundsService();
      final RefundsController controller = RefundsController(refundsService: service);

      expect(controller.hasLoaded, isFalse);
      expect(controller.data.requests, isEmpty);

      final Future<void> pendingLoad = controller.loadRefunds();
      expect(controller.isLoading, isTrue);
      expect(controller.isInitialLoading, isTrue);
      await pendingLoad;

      expect(controller.isLoading, isFalse);
      expect(controller.hasLoaded, isTrue);
      expect(controller.data.requests.single.id, 'refund_1');
      expect(service.queries.single.limit, 10);

      await controller.selectStatus(RefundStatus.requested);
      expect(controller.selectedStatus, RefundStatus.requested);
      expect(service.queries.last.status, RefundStatus.requested);

      await controller.updateSearchQuery('88417');
      expect(service.queries.last.search, '88417');

      await controller.loadRefundRequest('refund_1');
      expect(controller.selectedDetail?.id, 'refund_1');

      final bool approved = await controller.approveSelected(comment: 'Approved after evidence review.');
      expect(approved, isTrue);
      expect(controller.selectedDetail?.status, RefundStatus.approved);
      expect(service.actionRequests.last.action, RefundAction.approve);
      expect(service.actionRequests.last.refundAmount, 45);

      await controller.loadRefundRequest('refund_1');
      final bool rejected = await controller.rejectSelected(
        reason: RefundRejectReason.notCoveredByPolicy,
        comment: 'Policy does not cover this case.',
      );
      expect(rejected, isTrue);
      expect(service.actionRequests.last.action, RefundAction.reject);
      expect(service.actionRequests.last.reason, RefundRejectReason.notCoveredByPolicy);
    });
  });
}

String _refundListEnvelope() {
  return jsonEncode(<String, dynamic>{
    'success': true,
    'data': <Map<String, dynamic>>[
      <String, dynamic>{
        'id': 'refund_1',
        'providerOrderId': 'provider_order_1',
        'orderNumber': '88417',
        'customer': <String, dynamic>{
          'name': 'Jane Cooper',
          'email': 'jane.cooper@example.com',
          'avatarUrl': 'https://cdn.example.com/jane.jpg',
        },
        'requestedAmount': 45,
        'currency': 'PKR',
        'status': 'REQUESTED',
        'customerReason': 'Item was damaged on arrival',
        'createdAt': '2026-10-23T18:10:00.000Z',
      },
    ],
    'meta': <String, dynamic>{'page': 1, 'limit': 20, 'total': 1, 'totalPages': 1},
  });
}

String _refundSummaryEnvelope() {
  return jsonEncode(<String, dynamic>{
    'success': true,
    'data': <String, dynamic>{
      'totalRequests': 6,
      'requestedRequests': 2,
      'approvedRequests': 1,
      'rejectedRequests': 1,
      'refundedRequests': 2,
      'failedRequests': 0,
      'totalRequestedAmount': 270,
      'currency': 'PKR',
    },
  });
}

String _rejectReasonsEnvelope() {
  return jsonEncode(<String, dynamic>{
    'success': true,
    'data': <String>['ITEM_DELIVERED_AS_DESCRIBED', 'NO_DAMAGE_EVIDENCE', 'OTHER'],
  });
}

String _refundDetailEnvelope() {
  return jsonEncode(<String, dynamic>{
    'success': true,
    'data': <String, dynamic>{
      'id': 'refund_1',
      'providerOrderId': 'provider_order_1',
      'orderNumber': '88417',
      'customer': <String, dynamic>{
        'name': 'Jane Cooper',
        'email': 'jane.cooper@example.com',
        'avatarUrl': 'https://cdn.example.com/jane.jpg',
      },
      'requestedAmount': 45,
      'currency': 'PKR',
      'status': 'REQUESTED',
      'customerReason': 'Item was damaged on arrival',
      'createdAt': '2026-10-23T18:10:00.000Z',
    },
  });
}

String _approvedRefundEnvelope() {
  return jsonEncode(<String, dynamic>{
    'success': true,
    'data': <String, dynamic>{
      'id': 'refund_1',
      'providerOrderId': 'provider_order_1',
      'orderNumber': '88417',
      'customer': <String, dynamic>{'name': 'Jane Cooper'},
      'requestedAmount': 45,
      'currency': 'PKR',
      'status': 'APPROVED',
      'customerReason': 'Item was damaged on arrival',
      'createdAt': '2026-10-23T18:10:00.000Z',
    },
  });
}

class _RecordingApiClient implements ApiClient {
  final List<_GetRequest> getRequests = <_GetRequest>[];
  final List<_PostRequest> postRequests = <_PostRequest>[];

  @override
  String? token;

  @override
  Future<void> cancelRequest() async {}

  @override
  Future<ApiResult<Response>> delete(String url, {Map<String, String>? headers}) async {
    return Success<Response>(Response('{}', 200));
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
    return Success<Response>(Response('{}', 200));
  }

  @override
  Future<ApiResult<Response>> post(
    String url,
    Map<String, dynamic> body, {
    Map<String, String>? headers,
  }) async {
    postRequests.add(_PostRequest(url, body));
    return Success<Response>(Response('{}', 200));
  }

  @override
  Future<ApiResult<Response>> put(
    String url,
    Map<String, dynamic> body, {
    Map<String, String>? headers,
  }) async {
    return Success<Response>(Response('{}', 200));
  }

  @override
  void updateHeader(String token, String languageCode) {}
}

class _ParallelRefundsRepo implements RefundsRepo {
  final ApiResult<Response> listResult;
  final ApiResult<Response> summaryResult;
  final ApiResult<Response> rejectReasonsResult;
  final ApiResult<Response> detailResult;
  final ApiResult<Response> actionResult;
  final List<String> startedCalls = <String>[];
  final List<Map<String, String>> listQueries = <Map<String, String>>[];
  final List<Map<String, dynamic>> actionBodies = <Map<String, dynamic>>[];

  final Completer<ApiResult<Response>> _listCompleter = Completer<ApiResult<Response>>();
  final Completer<ApiResult<Response>> _summaryCompleter = Completer<ApiResult<Response>>();
  final Completer<ApiResult<Response>> _reasonsCompleter = Completer<ApiResult<Response>>();
  final Completer<ApiResult<Response>> _detailCompleter = Completer<ApiResult<Response>>();
  final Completer<ApiResult<Response>> _actionCompleter = Completer<ApiResult<Response>>();

  _ParallelRefundsRepo({
    required this.listResult,
    required this.summaryResult,
    required this.rejectReasonsResult,
    required this.detailResult,
    required this.actionResult,
  });

  void completeInitialReads() {
    _listCompleter.complete(listResult);
    _summaryCompleter.complete(summaryResult);
    _reasonsCompleter.complete(rejectReasonsResult);
  }

  void completeDetailReads() {
    _detailCompleter.complete(detailResult);
    _actionCompleter.complete(actionResult);
  }

  @override
  Future<ApiResult<Response>> getRefundRequests(Map<String, String> queryParams) {
    startedCalls.add('list');
    listQueries.add(queryParams);
    return _listCompleter.future;
  }

  @override
  Future<ApiResult<Response>> getSummary() {
    startedCalls.add('summary');
    return _summaryCompleter.future;
  }

  @override
  Future<ApiResult<Response>> getRejectReasons() {
    startedCalls.add('reasons');
    return _reasonsCompleter.future;
  }

  @override
  Future<ApiResult<Response>> getRefundRequest(String id) {
    startedCalls.add('detail:$id');
    return _detailCompleter.future;
  }

  @override
  Future<ApiResult<Response>> runRefundAction(String id, Map<String, dynamic> body) {
    startedCalls.add('action:$id');
    actionBodies.add(body);
    return _actionCompleter.future;
  }
}

class _FakeRefundsService implements RefundsService {
  final List<RefundQueryModel> queries = <RefundQueryModel>[];
  final List<RefundActionRequestModel> actionRequests = <RefundActionRequestModel>[];

  @override
  Future<RefundsData> getRefundsData({RefundQueryModel query = const RefundQueryModel(limit: 10)}) async {
    queries.add(query);
    await Future<void>.delayed(Duration.zero);
    return RefundsData(
      summary: const RefundSummaryModel(totalRequests: 1, requestedRequests: 1, currency: 'PKR'),
      requests: <RefundRequestModel>[_requestedRefund()],
      rejectReasons: RefundRejectReasonModel.defaults,
    );
  }

  @override
  Future<RefundRequestModel?> getRefundRequest(String id) async {
    await Future<void>.delayed(Duration.zero);
    return _requestedRefund();
  }

  @override
  Future<List<RefundRejectReasonModel>> getRejectReasons() async {
    return RefundRejectReasonModel.defaults;
  }

  @override
  Future<RefundRequestModel?> runRefundAction({
    required String id,
    required RefundActionRequestModel request,
  }) async {
    actionRequests.add(request);
    await Future<void>.delayed(Duration.zero);
    return _requestedRefund().copyWith(
      status: request.action == RefundAction.approve ? RefundStatus.approved : RefundStatus.rejected,
    );
  }

  RefundRequestModel _requestedRefund() {
    return const RefundRequestModel(
      id: 'refund_1',
      providerOrderId: 'provider_order_1',
      orderNumber: '88417',
      customer: RefundCustomerModel(name: 'Jane Cooper', email: 'jane.cooper@example.com'),
      requestedAmount: 45,
      currency: 'PKR',
      status: RefundStatus.requested,
      rawStatus: 'REQUESTED',
      customerReason: 'Item was damaged on arrival',
      createdAtText: 'Oct 23, 2026',
    );
  }
}

class _GetRequest {
  final String uri;
  final Map<String, String>? queryParams;

  const _GetRequest(this.uri, this.queryParams);

  @override
  bool operator ==(Object other) {
    return other is _GetRequest &&
        other.uri == uri &&
        mapEquals<String, String>(other.queryParams, queryParams);
  }

  @override
  int get hashCode => Object.hash(uri, queryParams);

  @override
  String toString() => 'GET $uri $queryParams';
}

class _PostRequest {
  final String uri;
  final Map<String, dynamic> body;

  const _PostRequest(this.uri, this.body);

  @override
  bool operator ==(Object other) {
    return other is _PostRequest && other.uri == uri && mapEquals<String, dynamic>(other.body, body);
  }

  @override
  int get hashCode => Object.hash(uri, body);

  @override
  String toString() => 'POST $uri $body';
}
