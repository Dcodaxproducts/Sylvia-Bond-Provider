class PayoutRequestModel {
  final double amount;
  final String payoutMethodId;
  final String idempotencyKey;

  const PayoutRequestModel({
    required this.amount,
    required this.payoutMethodId,
    required this.idempotencyKey,
  });

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'amount': amount,
      'payoutMethodId': payoutMethodId,
      'idempotencyKey': idempotencyKey,
    };
  }
}

class PayoutActionRequestModel {
  final String action;
  final String? reason;

  const PayoutActionRequestModel({required this.action, this.reason});

  const PayoutActionRequestModel.cancel({this.reason}) : action = 'CANCEL';

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> body = <String, dynamic>{'action': action};
    if (reason != null && reason!.isNotEmpty) {
      body['reason'] = reason;
    }
    return body;
  }
}

class BankAccountRequestModel {
  final String accountHolderName;
  final String bankName;
  final String accountType;
  final String country;
  final String currency;
  final String? routingNumber;
  final String? accountNumber;
  final String? iban;
  final bool? isDefault;

  const BankAccountRequestModel({
    required this.accountHolderName,
    required this.bankName,
    required this.accountType,
    required this.country,
    required this.currency,
    this.routingNumber,
    this.accountNumber,
    this.iban,
    this.isDefault,
  });

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> body = <String, dynamic>{
      'accountHolderName': accountHolderName,
      'bankName': bankName,
      'accountType': accountType,
      'country': country,
      'currency': currency,
    };
    if (routingNumber != null && routingNumber!.isNotEmpty) body['routingNumber'] = routingNumber;
    if (accountNumber != null && accountNumber!.isNotEmpty) body['accountNumber'] = accountNumber;
    if (iban != null && iban!.isNotEmpty) body['iban'] = iban;
    if (isDefault != null) body['isDefault'] = isDefault;
    return body;
  }
}

class PayoutMethodUpdateRequestModel {
  final String? accountHolderName;
  final String? bankName;
  final bool? isActive;

  const PayoutMethodUpdateRequestModel({this.accountHolderName, this.bankName, this.isActive});

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> body = <String, dynamic>{};
    if (accountHolderName != null && accountHolderName!.isNotEmpty) {
      body['accountHolderName'] = accountHolderName;
    }
    if (bankName != null && bankName!.isNotEmpty) {
      body['bankName'] = bankName;
    }
    if (isActive != null) {
      body['isActive'] = isActive;
    }
    return body;
  }
}

class PayoutMethodVerifyRequestModel {
  final String verificationMethod;
  final String? publicToken;

  const PayoutMethodVerifyRequestModel({required this.verificationMethod, this.publicToken});

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> body = <String, dynamic>{'verificationMethod': verificationMethod};
    if (publicToken != null && publicToken!.isNotEmpty) {
      body['publicToken'] = publicToken;
    }
    return body;
  }
}
