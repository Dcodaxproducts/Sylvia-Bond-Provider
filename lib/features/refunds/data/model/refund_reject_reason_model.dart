import '../enum/refund_reject_reason.dart';
import 'refund_value_parser.dart';

class RefundRejectReasonModel {
  final RefundRejectReason reason;
  final String labelKey;

  const RefundRejectReasonModel({required this.reason, required this.labelKey});

  static const List<RefundRejectReasonModel> defaults = <RefundRejectReasonModel>[
    RefundRejectReasonModel(
      reason: RefundRejectReason.itemDeliveredAsDescribed,
      labelKey: 'item_delivered_as_described',
    ),
    RefundRejectReasonModel(reason: RefundRejectReason.noDamageEvidence, labelKey: 'no_damage_evidence'),
    RefundRejectReasonModel(
      reason: RefundRejectReason.refundWindowExpired,
      labelKey: 'refund_window_expired',
    ),
    RefundRejectReasonModel(reason: RefundRejectReason.notCoveredByPolicy, labelKey: 'not_covered_by_policy'),
    RefundRejectReasonModel(reason: RefundRejectReason.other, labelKey: 'other'),
  ];

  factory RefundRejectReasonModel.fromJson(dynamic value) {
    final String raw = value is Map<String, dynamic>
        ? RefundValueParser.stringValue(value['code'] ?? value['reason'] ?? value['value']).toUpperCase()
        : RefundValueParser.stringValue(value).toUpperCase();
    final String label = value is Map<String, dynamic> ? RefundValueParser.stringValue(value['label']) : '';
    final RefundRejectReason reason = _reasonFromRaw(raw);

    return RefundRejectReasonModel(reason: reason, labelKey: label.isEmpty ? reason.labelKey : label);
  }
}

RefundRejectReason _reasonFromRaw(String raw) {
  for (final RefundRejectReason reason in RefundRejectReason.values) {
    if (reason.apiValue == raw) {
      return reason;
    }
  }
  return RefundRejectReason.other;
}
