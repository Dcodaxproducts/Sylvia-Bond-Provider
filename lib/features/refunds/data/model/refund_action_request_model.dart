import '../enum/refund_action.dart';
import '../enum/refund_reject_reason.dart';

class RefundActionRequestModel {
  final RefundAction action;
  final RefundRejectReason? reason;
  final String? comment;
  final double? refundAmount;
  final bool notifyCustomer;

  const RefundActionRequestModel({
    required this.action,
    this.reason,
    this.comment,
    this.refundAmount,
    this.notifyCustomer = true,
  });

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> body = <String, dynamic>{
      'action': action.apiValue,
      'notifyCustomer': notifyCustomer,
    };
    final String? normalizedComment = comment?.trim();

    if (action == RefundAction.reject && reason != null) {
      body['reason'] = reason!.apiValue;
    }
    if (action == RefundAction.approve && refundAmount != null) {
      body['refundAmount'] = refundAmount;
    }
    if (normalizedComment != null && normalizedComment.isNotEmpty) {
      body['comment'] = normalizedComment;
    }
    return body;
  }
}
