import 'package:sylvia_bond_provider/features/payouts/data/model/value_parser.dart';

class EarningsLedgerModel {
  final String id;
  final String titleKey;
  final String amount;
  final String dateKey;
  final String typeKey;
  final String statusKey;

  const EarningsLedgerModel({
    required this.id,
    required this.titleKey,
    required this.amount,
    required this.dateKey,
    required this.typeKey,
    required this.statusKey,
  });

  factory EarningsLedgerModel.fromJson(Map<String, dynamic> json) {
    final String currency = payoutString(json['currency'], fallback: 'USD');
    final String type = payoutString(json['type'], fallback: 'ORDER_EARNING');
    return EarningsLedgerModel(
      id: payoutString(json['id']),
      titleKey: payoutString(json['description'], fallback: type),
      amount: payoutMoney(json['amount'], currency: currency),
      dateKey: payoutDateLabel(json['createdAt'] ?? json['availableAt']),
      typeKey: type,
      statusKey: payoutString(json['status'], fallback: 'AVAILABLE'),
    );
  }
}
