import 'package:sylvia_bond_provider/features/payouts/data/enum/payout_status.dart';
import 'package:sylvia_bond_provider/features/payouts/data/model/value_parser.dart';

class PayoutMethodModel {
  final String id;
  final String titleKey;
  final String subtitleKey;
  final String bankNameKey;
  final String accountHolderName;
  final String accountEnding;
  final PayoutMethodType type;
  final bool isPrimary;
  final bool isVerified;
  final bool isActive;

  const PayoutMethodModel({
    required this.id,
    required this.titleKey,
    required this.subtitleKey,
    required this.bankNameKey,
    this.accountHolderName = '',
    required this.accountEnding,
    required this.type,
    this.isPrimary = false,
    this.isVerified = false,
    this.isActive = true,
  });

  factory PayoutMethodModel.fromJson(Map<String, dynamic> json) {
    final String rawType = payoutString(json['type'], fallback: 'BANK_ACCOUNT').toUpperCase();
    final String bankName = payoutString(
      json['bankName'],
      fallback: payoutString(json['accountHolderName'], fallback: 'bank_payment'),
    );
    final String maskedAccount = payoutString(
      json['maskedAccount'],
      fallback: payoutString(json['accountNumber']),
    );
    final String lastFour = payoutString(json['last4'], fallback: payoutLastFour(maskedAccount));
    final String verificationStatus = payoutString(json['verificationStatus']).toUpperCase();

    return PayoutMethodModel(
      id: payoutString(json['id']),
      titleKey: bankName,
      subtitleKey: maskedAccount.isEmpty
          ? (lastFour.isEmpty ? 'secure_encrypted' : 'ending_$lastFour')
          : maskedAccount,
      bankNameKey: bankName,
      accountHolderName: payoutString(json['accountHolderName']),
      accountEnding: lastFour,
      type: PayoutMethodType.values.firstWhere(
        (PayoutMethodType type) => type.apiValue == rawType,
        orElse: () => rawType.contains('CARD') ? PayoutMethodType.card : PayoutMethodType.bank,
      ),
      isPrimary: payoutBool(json['isDefault']) || payoutBool(json['isPrimary']),
      isVerified: verificationStatus == 'VERIFIED' || payoutBool(json['isVerified']),
      isActive: json.containsKey('isActive') ? payoutBool(json['isActive']) : true,
    );
  }

  factory PayoutMethodModel.empty() => const PayoutMethodModel(
    id: '',
    titleKey: 'add_method',
    subtitleKey: 'secure_encrypted',
    bankNameKey: 'bank_payment',
    accountHolderName: '',
    accountEnding: '',
    type: PayoutMethodType.bank,
  );

  PayoutMethodModel copyWith({
    String? id,
    String? titleKey,
    String? subtitleKey,
    String? bankNameKey,
    String? accountHolderName,
    String? accountEnding,
    PayoutMethodType? type,
    bool? isPrimary,
    bool? isVerified,
    bool? isActive,
  }) {
    return PayoutMethodModel(
      id: id ?? this.id,
      titleKey: titleKey ?? this.titleKey,
      subtitleKey: subtitleKey ?? this.subtitleKey,
      bankNameKey: bankNameKey ?? this.bankNameKey,
      accountHolderName: accountHolderName ?? this.accountHolderName,
      accountEnding: accountEnding ?? this.accountEnding,
      type: type ?? this.type,
      isPrimary: isPrimary ?? this.isPrimary,
      isVerified: isVerified ?? this.isVerified,
      isActive: isActive ?? this.isActive,
    );
  }
}
