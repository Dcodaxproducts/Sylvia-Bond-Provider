import 'refund_value_parser.dart';

class RefundSummaryModel {
  final int totalRequests;
  final int requestedRequests;
  final int approvedRequests;
  final int rejectedRequests;
  final int refundedRequests;
  final int failedRequests;
  final double totalRequestedAmount;
  final String currency;

  const RefundSummaryModel({
    this.totalRequests = 0,
    this.requestedRequests = 0,
    this.approvedRequests = 0,
    this.rejectedRequests = 0,
    this.refundedRequests = 0,
    this.failedRequests = 0,
    this.totalRequestedAmount = 0,
    this.currency = 'PKR',
  });

  String get totalRequestedAmountText => RefundValueParser.money(totalRequestedAmount, currency: currency);

  factory RefundSummaryModel.fromJson(Map<String, dynamic> json) {
    return RefundSummaryModel(
      totalRequests: RefundValueParser.intValue(json['totalRequests'] ?? json['total']),
      requestedRequests: RefundValueParser.intValue(json['requestedRequests'] ?? json['requested']),
      approvedRequests: RefundValueParser.intValue(json['approvedRequests'] ?? json['approved']),
      rejectedRequests: RefundValueParser.intValue(json['rejectedRequests'] ?? json['rejected']),
      refundedRequests: RefundValueParser.intValue(json['refundedRequests'] ?? json['refunded']),
      failedRequests: RefundValueParser.intValue(json['failedRequests'] ?? json['failed']),
      totalRequestedAmount: RefundValueParser.doubleValue(json['totalRequestedAmount'] ?? json['amount']),
      currency: RefundValueParser.stringValue(json['currency'], fallback: 'PKR'),
    );
  }
}
