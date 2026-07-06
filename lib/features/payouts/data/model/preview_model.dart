import 'package:sylvia_bond_provider/features/payouts/data/model/value_parser.dart';

class PayoutPreviewModel {
  final String amount;
  final String processingFee;
  final String totalToReceive;
  final String currency;

  const PayoutPreviewModel({
    required this.amount,
    required this.processingFee,
    required this.totalToReceive,
    this.currency = 'USD',
  });

  factory PayoutPreviewModel.fromJson(Map<String, dynamic> json) {
    final String currency = payoutString(json['currency'], fallback: 'USD');
    return PayoutPreviewModel(
      amount: payoutMoney(json['amount'], currency: currency),
      processingFee: payoutMoney(json['processingFee'] ?? json['fee'], currency: currency),
      totalToReceive: payoutMoney(json['totalToReceive'] ?? json['netAmount'], currency: currency),
      currency: currency,
    );
  }
}
