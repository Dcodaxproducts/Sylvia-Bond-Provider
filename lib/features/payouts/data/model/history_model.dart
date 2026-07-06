import 'package:sylvia_bond_provider/features/payouts/data/enum/payout_status.dart';
import 'package:sylvia_bond_provider/features/payouts/data/model/value_parser.dart';

class PayoutHistoryModel {
  final String idKey;
  final String titleKey;
  final String dateKey;
  final String amount;
  final PayoutStatus status;

  const PayoutHistoryModel({
    required this.idKey,
    required this.titleKey,
    required this.dateKey,
    required this.amount,
    required this.status,
  });

  factory PayoutHistoryModel.fromJson(Map<String, dynamic> json) {
    final String currency = payoutString(json['currency'], fallback: 'USD');
    final String statusValue = payoutString(json['status']).toUpperCase();
    final Object? destination = json['destination'];
    final String destinationBank = destination is Map<String, dynamic>
        ? payoutString(destination['bankName'], fallback: 'payout_to_bank')
        : 'payout_to_bank';

    return PayoutHistoryModel(
      idKey: payoutString(
        json['reference'],
        fallback: payoutString(json['payoutNumber'], fallback: payoutString(json['id'])),
      ),
      titleKey: destinationBank == 'payout_to_bank' ? destinationBank : 'payout_to_bank',
      dateKey: payoutDateLabel(json['createdAt'] ?? json['processedAt']),
      amount: payoutMoney(json['amount'] ?? json['totalToReceive'], currency: currency),
      status: PayoutStatus.values.firstWhere(
        (PayoutStatus status) => status.apiValue == statusValue,
        orElse: () => statusValue == 'PROCESSING' ? PayoutStatus.pending : PayoutStatus.failed,
      ),
    );
  }

  factory PayoutHistoryModel.empty() => const PayoutHistoryModel(
    idKey: '',
    titleKey: '',
    dateKey: '',
    amount: r'$0.00',
    status: PayoutStatus.pending,
  );

  PayoutHistoryModel copyWith({
    String? idKey,
    String? titleKey,
    String? dateKey,
    String? amount,
    PayoutStatus? status,
  }) {
    return PayoutHistoryModel(
      idKey: idKey ?? this.idKey,
      titleKey: titleKey ?? this.titleKey,
      dateKey: dateKey ?? this.dateKey,
      amount: amount ?? this.amount,
      status: status ?? this.status,
    );
  }
}
