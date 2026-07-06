import 'refund_list_model.dart';
import 'refund_reject_reason_model.dart';
import 'refund_request_model.dart';
import 'refund_summary_model.dart';

class RefundsData {
  final RefundSummaryModel summary;
  final List<RefundRequestModel> requests;
  final List<RefundRejectReasonModel> rejectReasons;
  final RefundListModel list;

  const RefundsData({
    this.summary = const RefundSummaryModel(),
    this.requests = const <RefundRequestModel>[],
    this.rejectReasons = RefundRejectReasonModel.defaults,
    this.list = const RefundListModel(),
  });

  const RefundsData.empty()
    : summary = const RefundSummaryModel(),
      requests = const <RefundRequestModel>[],
      rejectReasons = RefundRejectReasonModel.defaults,
      list = const RefundListModel();

  RefundsData copyWith({
    RefundSummaryModel? summary,
    List<RefundRequestModel>? requests,
    List<RefundRejectReasonModel>? rejectReasons,
    RefundListModel? list,
  }) {
    return RefundsData(
      summary: summary ?? this.summary,
      requests: requests ?? this.requests,
      rejectReasons: rejectReasons ?? this.rejectReasons,
      list: list ?? this.list,
    );
  }
}
