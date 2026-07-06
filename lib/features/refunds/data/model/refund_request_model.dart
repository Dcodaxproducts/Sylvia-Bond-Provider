import '../enum/refund_status.dart';
import 'refund_customer_model.dart';
import 'refund_value_parser.dart';

class RefundRequestModel {
  final String id;
  final String providerOrderId;
  final String orderNumber;
  final RefundCustomerModel customer;
  final double requestedAmount;
  final String currency;
  final RefundStatus status;
  final String rawStatus;
  final String customerReason;
  final String createdAt;
  final String createdAtText;

  const RefundRequestModel({
    required this.id,
    this.providerOrderId = '',
    this.orderNumber = '',
    this.customer = const RefundCustomerModel(),
    this.requestedAmount = 0,
    this.currency = 'PKR',
    this.status = RefundStatus.requested,
    this.rawStatus = 'REQUESTED',
    this.customerReason = '',
    this.createdAt = '',
    this.createdAtText = '',
  });

  String get amountText => RefundValueParser.money(requestedAmount, currency: currency);

  factory RefundRequestModel.fromJson(Map<String, dynamic> json) {
    final String rawStatus = RefundValueParser.stringValue(
      json['status'],
      fallback: 'REQUESTED',
    ).toUpperCase();
    final String createdAt = RefundValueParser.stringValue(json['createdAt']);
    final Object? customerJson = json['customer'];

    return RefundRequestModel(
      id: RefundValueParser.stringValue(json['id']),
      providerOrderId: RefundValueParser.stringValue(json['providerOrderId']),
      orderNumber: RefundValueParser.stringValue(json['orderNumber']),
      customer: customerJson is Map<String, dynamic>
          ? RefundCustomerModel.fromJson(customerJson)
          : const RefundCustomerModel(),
      requestedAmount: RefundValueParser.doubleValue(json['requestedAmount'] ?? json['amount']),
      currency: RefundValueParser.stringValue(json['currency'], fallback: 'PKR'),
      status: _statusFromRaw(rawStatus),
      rawStatus: rawStatus,
      customerReason: RefundValueParser.stringValue(json['customerReason'] ?? json['reason']),
      createdAt: createdAt,
      createdAtText: RefundValueParser.dateText(createdAt),
    );
  }

  RefundRequestModel copyWith({
    String? id,
    String? providerOrderId,
    String? orderNumber,
    RefundCustomerModel? customer,
    double? requestedAmount,
    String? currency,
    RefundStatus? status,
    String? rawStatus,
    String? customerReason,
    String? createdAt,
    String? createdAtText,
  }) {
    return RefundRequestModel(
      id: id ?? this.id,
      providerOrderId: providerOrderId ?? this.providerOrderId,
      orderNumber: orderNumber ?? this.orderNumber,
      customer: customer ?? this.customer,
      requestedAmount: requestedAmount ?? this.requestedAmount,
      currency: currency ?? this.currency,
      status: status ?? this.status,
      rawStatus: rawStatus ?? this.rawStatus,
      customerReason: customerReason ?? this.customerReason,
      createdAt: createdAt ?? this.createdAt,
      createdAtText: createdAtText ?? this.createdAtText,
    );
  }
}

RefundStatus _statusFromRaw(String rawStatus) {
  for (final RefundStatus status in RefundStatus.values) {
    if (status.apiValue == rawStatus) {
      return status;
    }
  }
  return RefundStatus.requested;
}
