import 'package:sylvia_bond_provider/features/payouts/data/model/value_parser.dart';

class EarningsSummaryModel {
  final String currency;
  final String totalEarnings;
  final String pendingPayouts;
  final String availableForPayout;
  final String paidOut;

  const EarningsSummaryModel({
    required this.currency,
    required this.totalEarnings,
    required this.pendingPayouts,
    required this.availableForPayout,
    required this.paidOut,
  });

  factory EarningsSummaryModel.fromJson(Map<String, dynamic> json) {
    final String currency = payoutString(json['currency'], fallback: 'USD');
    return EarningsSummaryModel(
      currency: currency,
      totalEarnings: payoutMoney(json['totalEarnings'] ?? json['netEarnings'], currency: currency),
      pendingPayouts: payoutMoney(json['pendingPayouts'] ?? json['pending'], currency: currency),
      availableForPayout: payoutMoney(json['availableForPayout'] ?? json['available'], currency: currency),
      paidOut: payoutMoney(json['paidOut'] ?? json['totalPaidOut'], currency: currency),
    );
  }
}
