import '../../data/model/models.dart';

abstract class RefundsService {
  Future<RefundsData> getRefundsData({RefundQueryModel query = const RefundQueryModel(limit: 10)});

  Future<RefundRequestModel?> getRefundRequest(String id);

  Future<List<RefundRejectReasonModel>> getRejectReasons();

  Future<RefundRequestModel?> runRefundAction({
    required String id,
    required RefundActionRequestModel request,
  });
}
