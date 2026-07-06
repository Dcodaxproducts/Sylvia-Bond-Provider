import '../../data/model/models.dart';

abstract class PayoutsService {
  Future<PayoutData> getPayoutData({
    PayoutQueryModel query = const PayoutQueryModel(limit: 5),
    EarningsQueryModel earningsQuery = const EarningsQueryModel(range: 'LAST_30_DAYS'),
    EarningsChartQueryModel earningsChartQuery = const EarningsChartQueryModel(range: 'DAILY'),
    EarningsLedgerQueryModel earningsLedgerQuery = const EarningsLedgerQueryModel(limit: 5),
  });

  Future<PayoutPreviewModel?> previewPayout({required PayoutPreviewQueryModel query});

  Future<PayoutHistoryModel?> requestPayout({required PayoutRequestModel request});

  Future<PayoutHistoryModel?> getPayoutDetails(String id);

  Future<PayoutHistoryModel?> cancelPayout({required String id, required PayoutActionRequestModel request});

  Future<PayoutMethodModel?> createBankAccount({required BankAccountRequestModel request});

  Future<PayoutMethodModel?> getPayoutMethod(String id);

  Future<PayoutMethodModel?> updatePayoutMethod({
    required String id,
    required PayoutMethodUpdateRequestModel request,
  });

  Future<bool> deletePayoutMethod(String id);

  Future<PayoutMethodModel?> setDefaultPayoutMethod(String id);

  Future<PayoutMethodModel?> verifyPayoutMethod({
    required String id,
    required PayoutMethodVerifyRequestModel request,
  });
}
