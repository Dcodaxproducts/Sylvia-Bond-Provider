import 'dart:convert';

import 'package:http/http.dart';
import 'package:sylvia_bond_provider/core/api/api_result.dart';

import '../../data/model/models.dart';
import '../../data/repository/payouts_repo.dart';
import 'payouts_service.dart';

class PayoutsServiceImpl implements PayoutsService {
  final PayoutsRepo payoutsRepo;

  const PayoutsServiceImpl({required this.payoutsRepo});

  @override
  Future<PayoutData> getPayoutData({
    PayoutQueryModel query = const PayoutQueryModel(limit: 5),
    EarningsQueryModel earningsQuery = const EarningsQueryModel(range: 'LAST_30_DAYS'),
    EarningsChartQueryModel earningsChartQuery = const EarningsChartQueryModel(range: 'DAILY'),
    EarningsLedgerQueryModel earningsLedgerQuery = const EarningsLedgerQueryModel(limit: 5),
  }) async {
    final PayoutData baseData = PayoutData.empty();
    PayoutData data = baseData;

    final Future<ApiResult<Response>> summaryFuture = payoutsRepo.getSummary();
    final Future<ApiResult<Response>> payoutsFuture = payoutsRepo.getPayouts(query.toQueryParams());
    final Future<ApiResult<Response>> methodsFuture = payoutsRepo.getPayoutMethods();
    final Future<ApiResult<Response>> earningsSummaryFuture = payoutsRepo.getEarningsSummary(
      earningsQuery.toQueryParams(),
    );
    final Future<ApiResult<Response>> earningsChartFuture = payoutsRepo.getEarningsChart(
      earningsChartQuery.toQueryParams(),
    );
    final Future<ApiResult<Response>> earningsLedgerFuture = payoutsRepo.getEarningsLedger(
      earningsLedgerQuery.toQueryParams(),
    );
    final List<ApiResult<Response>> results = await Future.wait<ApiResult<Response>>(
      <Future<ApiResult<Response>>>[
        summaryFuture,
        payoutsFuture,
        methodsFuture,
        earningsSummaryFuture,
        earningsChartFuture,
        earningsLedgerFuture,
      ],
    );

    final ApiResult<Response> summaryResult = results[0];
    if (summaryResult case Success<Response>(data: final Response response)) {
      final Map<String, dynamic>? summary = _dataMap(response);
      if (summary != null) {
        data = _applySummary(data, summary);
      }
    }

    final ApiResult<Response> payoutsResult = results[1];
    if (payoutsResult case Success<Response>(data: final Response response)) {
      final List<PayoutHistoryModel>? history = _historyList(response);
      if (history != null) {
        data = data.copyWith(
          history: history,
          chartPoints: history.isEmpty ? const <PayoutChartPointModel>[] : _chartFromHistory(history),
        );
      }
    }

    final ApiResult<Response> methodsResult = results[2];
    if (methodsResult case Success<Response>(data: final Response response)) {
      final List<PayoutMethodModel>? methods = _methodList(response);
      if (methods != null) {
        data = data.copyWith(methods: methods);
      }
    }

    final ApiResult<Response> earningsSummaryResult = results[3];
    if (earningsSummaryResult case Success<Response>(data: final Response response)) {
      final Map<String, dynamic>? summary = _dataMap(response);
      if (summary != null) {
        data = _applyEarningsSummary(data, EarningsSummaryModel.fromJson(summary));
      }
    }

    final ApiResult<Response> earningsChartResult = results[4];
    if (earningsChartResult case Success<Response>(data: final Response response)) {
      final EarningsChartModel chart = EarningsChartModel.fromData(_data(response));
      if (chart.points.isNotEmpty) {
        data = data.copyWith(chartPoints: chart.points);
      }
    }

    final ApiResult<Response> earningsLedgerResult = results[5];
    if (earningsLedgerResult case Success<Response>(data: final Response response)) {
      final List<EarningsLedgerModel>? ledger = _earningsLedgerList(response);
      if (ledger != null) {
        data = data.copyWith(earningsLedger: ledger);
      }
    }

    return data;
  }

  @override
  Future<PayoutPreviewModel?> previewPayout({required PayoutPreviewQueryModel query}) async {
    final ApiResult<Response> result = await payoutsRepo.previewPayout(query.toQueryParams());
    if (result case Success<Response>(data: final Response response)) {
      final Map<String, dynamic>? data = _dataMap(response);
      return data == null ? null : PayoutPreviewModel.fromJson(data);
    }
    return null;
  }

  @override
  Future<PayoutHistoryModel?> requestPayout({required PayoutRequestModel request}) async {
    final ApiResult<Response> result = await payoutsRepo.requestPayout(request.toJson());
    return _historyFromResult(result);
  }

  @override
  Future<PayoutHistoryModel?> getPayoutDetails(String id) async {
    final ApiResult<Response> result = await payoutsRepo.getPayout(id);
    return _historyFromResult(result);
  }

  @override
  Future<PayoutHistoryModel?> cancelPayout({
    required String id,
    required PayoutActionRequestModel request,
  }) async {
    final ApiResult<Response> result = await payoutsRepo.runPayoutAction(id, request.toJson());
    return _historyFromResult(result);
  }

  @override
  Future<PayoutMethodModel?> createBankAccount({required BankAccountRequestModel request}) async {
    final ApiResult<Response> result = await payoutsRepo.createBankAccount(request.toJson());
    return _methodFromResult(result);
  }

  @override
  Future<PayoutMethodModel?> getPayoutMethod(String id) async {
    final ApiResult<Response> result = await payoutsRepo.getPayoutMethod(id);
    return _methodFromResult(result);
  }

  @override
  Future<PayoutMethodModel?> updatePayoutMethod({
    required String id,
    required PayoutMethodUpdateRequestModel request,
  }) async {
    final ApiResult<Response> result = await payoutsRepo.updatePayoutMethod(id, request.toJson());
    return _methodFromResult(result);
  }

  @override
  Future<bool> deletePayoutMethod(String id) async {
    final ApiResult<Response> result = await payoutsRepo.deletePayoutMethod(id);
    return result is Success<Response>;
  }

  @override
  Future<PayoutMethodModel?> setDefaultPayoutMethod(String id) async {
    final ApiResult<Response> result = await payoutsRepo.setDefaultPayoutMethod(id);
    return _methodFromResult(result);
  }

  @override
  Future<PayoutMethodModel?> verifyPayoutMethod({
    required String id,
    required PayoutMethodVerifyRequestModel request,
  }) async {
    final ApiResult<Response> result = await payoutsRepo.verifyPayoutMethod(id, request.toJson());
    return _methodFromResult(result);
  }

  PayoutData _applySummary(PayoutData data, Map<String, dynamic> summary) {
    final String currency = payoutString(summary['currency'], fallback: 'USD');
    final String totalPaidOut = payoutMoney(
      summary['totalPaidOut'] ?? summary['totalBalance'],
      currency: currency,
    );
    final String pending = payoutMoney(summary['pendingPayouts'], currency: currency);
    final String available = payoutMoney(
      summary['availableForPayout'] ?? summary['totalPaidOut'],
      currency: currency,
    );
    final String netEarnings = payoutMoney(
      summary['netEarnings'] ?? summary['totalPaidOut'],
      currency: currency,
    );
    final String giftCredits = payoutMoney(summary['giftCredits'], currency: currency);

    return data.copyWith(
      totalBalance: totalPaidOut,
      giftCredits: giftCredits,
      netEarnings: netEarnings,
      pendingPayouts: pending,
      availableForPayout: available,
      summaryMetrics: <PayoutSummaryMetricModel>[
        PayoutSummaryMetricModel(
          titleKey: 'total_earnings',
          amount: netEarnings,
          subtitleKey: 'from_last_month',
        ),
        PayoutSummaryMetricModel(
          titleKey: 'pending_payouts',
          amount: pending,
          subtitleKey: 'expected_oct_24',
        ),
        PayoutSummaryMetricModel(
          titleKey: 'available_for_payout',
          amount: available,
          subtitleKey: 'ready_to_withdraw',
          highlightAmount: true,
        ),
      ],
    );
  }

  PayoutData _applyEarningsSummary(PayoutData data, EarningsSummaryModel summary) {
    return data.copyWith(
      netEarnings: summary.totalEarnings,
      summaryMetrics: <PayoutSummaryMetricModel>[
        PayoutSummaryMetricModel(
          titleKey: 'total_earnings',
          amount: summary.totalEarnings,
          subtitleKey: 'from_last_month',
        ),
        PayoutSummaryMetricModel(
          titleKey: 'pending_payouts',
          amount: data.pendingPayouts,
          subtitleKey: 'expected_oct_24',
        ),
        PayoutSummaryMetricModel(
          titleKey: 'available_for_payout',
          amount: data.availableForPayout,
          subtitleKey: 'ready_to_withdraw',
          highlightAmount: true,
        ),
      ],
    );
  }

  List<PayoutChartPointModel> _chartFromHistory(List<PayoutHistoryModel> history) {
    final List<PayoutHistoryModel> recent = history.take(7).toList(growable: false);
    final List<double> amounts = recent
        .map((PayoutHistoryModel payout) => payoutDouble(payout.amount))
        .toList(growable: false);
    final double maxAmount = amounts.fold<double>(
      0,
      (double max, double amount) => amount > max ? amount : max,
    );
    const List<String> labels = <String>['mon', 'tue', 'wed', 'thu', 'fri', 'sat', 'sun'];

    return List<PayoutChartPointModel>.generate(recent.length, (int index) {
      final double normalized = maxAmount <= 0 ? 0.2 : (amounts[index] / maxAmount).clamp(0.12, 1).toDouble();
      return PayoutChartPointModel(labelKey: labels[index % labels.length], normalizedValue: normalized);
    });
  }

  PayoutHistoryModel? _historyFromResult(ApiResult<Response> result) {
    if (result case Success<Response>(data: final Response response)) {
      final Map<String, dynamic>? data = _dataMap(response);
      return data == null ? null : PayoutHistoryModel.fromJson(data);
    }
    return null;
  }

  PayoutMethodModel? _methodFromResult(ApiResult<Response> result) {
    if (result case Success<Response>(data: final Response response)) {
      final Map<String, dynamic>? data = _dataMap(response);
      return data == null ? null : PayoutMethodModel.fromJson(data);
    }
    return null;
  }

  List<PayoutHistoryModel>? _historyList(Response response) {
    final Object? data = _data(response);
    if (data is List) {
      return data.whereType<Map<String, dynamic>>().map(PayoutHistoryModel.fromJson).toList(growable: false);
    }
    if (data is Map<String, dynamic>) {
      final Object? items = data['items'] ?? data['payouts'];
      if (items is List) {
        return items
            .whereType<Map<String, dynamic>>()
            .map(PayoutHistoryModel.fromJson)
            .toList(growable: false);
      }
    }
    return null;
  }

  List<PayoutMethodModel>? _methodList(Response response) {
    final Object? data = _data(response);
    if (data is List) {
      return data.whereType<Map<String, dynamic>>().map(PayoutMethodModel.fromJson).toList(growable: false);
    }
    if (data is Map<String, dynamic>) {
      final List<PayoutMethodModel> methods = <PayoutMethodModel>[];
      final Object? methodItems = data['methods'];
      if (methodItems is List) {
        methods.addAll(methodItems.whereType<Map<String, dynamic>>().map(PayoutMethodModel.fromJson));
      }
      final Object? primary = data['primary'];
      if (methods.isEmpty && primary is Map<String, dynamic>) {
        methods.add(PayoutMethodModel.fromJson(primary).copyWith(isPrimary: true));
      }
      return methods;
    }
    return null;
  }

  List<EarningsLedgerModel>? _earningsLedgerList(Response response) {
    final Object? data = _data(response);
    if (data is List) {
      return data.whereType<Map<String, dynamic>>().map(EarningsLedgerModel.fromJson).toList(growable: false);
    }
    if (data is Map<String, dynamic>) {
      final Object? items = data['items'] ?? data['ledger'] ?? data['entries'];
      if (items is List) {
        return items
            .whereType<Map<String, dynamic>>()
            .map(EarningsLedgerModel.fromJson)
            .toList(growable: false);
      }
    }
    return null;
  }

  Map<String, dynamic>? _dataMap(Response response) {
    final Object? data = _data(response);
    return data is Map<String, dynamic> ? data : null;
  }

  Object? _data(Response response) {
    if (response.body.isEmpty) {
      return null;
    }
    final Object? decoded = jsonDecode(response.body);
    if (decoded is Map<String, dynamic>) {
      return decoded['data'];
    }
    return null;
  }
}
