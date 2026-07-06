import 'package:sylvia_bond_provider/imports.dart';

enum PayoutStatus {
  all('all_time', 'ALL', AppColors.primary, Color(0xFFF2E6F7), Iconsax.wallet_money),
  completed('completed', 'COMPLETED', Color(0xFF16A34A), Color(0xFFDFF8E8), Iconsax.tick_circle),
  pending('pending', 'PENDING', Color(0xFFF59E0B), Color(0xFFFFF3C4), Iconsax.clock),
  failed('failed', 'FAILED', Color(0xFFEF4444), Color(0xFFFFE1E4), Iconsax.close_circle);

  const PayoutStatus(this.labelKey, this.apiValue, this.foregroundColor, this.backgroundColor, this.icon);

  final String labelKey;
  final String apiValue;
  final Color foregroundColor;
  final Color backgroundColor;
  final IconData icon;
}

enum PayoutMethodType {
  bank('bank_payment', 'BANK_ACCOUNT', Iconsax.bank),
  card('credit_debit_card', 'CARD', Iconsax.card);

  const PayoutMethodType(this.labelKey, this.apiValue, this.icon);

  final String labelKey;
  final String apiValue;
  final IconData icon;
}

enum PayoutBankAccountType {
  checking('checking', 'CHECKING'),
  savings('savings', 'SAVINGS'),
  current('current_account', 'CURRENT'),
  other('other', 'OTHER');

  const PayoutBankAccountType(this.labelKey, this.apiValue);

  final String labelKey;
  final String apiValue;
}
