import 'dart:convert';

import 'package:http/http.dart';
import 'package:sylvia_bond_provider/core/api/api_result.dart';

import '../../data/model/models.dart';
import '../../data/repository/refunds_repo.dart';
import 'refunds_service.dart';

class RefundsServiceImpl implements RefundsService {
  final RefundsRepo refundsRepo;

  const RefundsServiceImpl({required this.refundsRepo});

  @override
  Future<RefundsData> getRefundsData({RefundQueryModel query = const RefundQueryModel(limit: 10)}) async {
    final Future<RefundListModel> listFuture = _getRefundRequests(query: query);
    final Future<RefundSummaryModel> summaryFuture = _getSummary();
    final Future<List<RefundRejectReasonModel>> reasonsFuture = getRejectReasons();

    final RefundListModel list = await listFuture;
    final RefundSummaryModel summary = await summaryFuture;
    final List<RefundRejectReasonModel> reasons = await reasonsFuture;

    return RefundsData(summary: summary, requests: list.items, rejectReasons: reasons, list: list);
  }

  @override
  Future<RefundRequestModel?> getRefundRequest(String id) async {
    final ApiResult<Response> result = await refundsRepo.getRefundRequest(id);
    if (result case Success(data: final Response response)) {
      final Map<String, dynamic>? data = _decodeDataMap(response.body);
      if (data != null) {
        return RefundRequestModel.fromJson(data);
      }
    }
    return null;
  }

  @override
  Future<List<RefundRejectReasonModel>> getRejectReasons() async {
    final ApiResult<Response> result = await refundsRepo.getRejectReasons();
    if (result case Success(data: final Response response)) {
      final Object? decoded = _decode(response.body);
      if (decoded is Map<String, dynamic>) {
        final Object? data = decoded['data'];
        if (data is List<dynamic>) {
          final List<RefundRejectReasonModel> reasons = data
              .map(RefundRejectReasonModel.fromJson)
              .toList(growable: false);
          return reasons.isEmpty ? RefundRejectReasonModel.defaults : reasons;
        }
      }
    }
    return RefundRejectReasonModel.defaults;
  }

  @override
  Future<RefundRequestModel?> runRefundAction({
    required String id,
    required RefundActionRequestModel request,
  }) async {
    final ApiResult<Response> result = await refundsRepo.runRefundAction(id, request.toJson());
    if (result case Success(data: final Response response)) {
      final Map<String, dynamic>? data = _decodeDataMap(response.body);
      if (data != null) {
        return RefundRequestModel.fromJson(data);
      }
    }
    return null;
  }

  Future<RefundListModel> _getRefundRequests({required RefundQueryModel query}) async {
    final ApiResult<Response> result = await refundsRepo.getRefundRequests(query.toQueryParams());
    if (result case Success(data: final Response response)) {
      final Object? decoded = _decode(response.body);
      if (decoded is Map<String, dynamic>) {
        return RefundListModel.fromJson(decoded);
      }
    }
    return const RefundListModel();
  }

  Future<RefundSummaryModel> _getSummary() async {
    final ApiResult<Response> result = await refundsRepo.getSummary();
    if (result case Success(data: final Response response)) {
      final Map<String, dynamic>? data = _decodeDataMap(response.body);
      if (data != null) {
        return RefundSummaryModel.fromJson(data);
      }
    }
    return const RefundSummaryModel();
  }

  Map<String, dynamic>? _decodeDataMap(String body) {
    final Object? decoded = _decode(body);
    if (decoded is Map<String, dynamic> && decoded['data'] is Map<String, dynamic>) {
      return decoded['data'] as Map<String, dynamic>;
    }
    return null;
  }

  Object? _decode(String body) {
    try {
      return jsonDecode(body);
    } catch (_) {
      return null;
    }
  }
}
