import 'package:sylvia_bond_provider/features/payouts/data/enum/payout_status.dart';

class PayoutQueryModel {
  final int? page;
  final int? limit;
  final String? range;
  final String? fromDate;
  final String? toDate;
  final PayoutStatus status;
  final String? sortBy;
  final String? sortOrder;

  const PayoutQueryModel({
    this.page,
    this.limit,
    this.range,
    this.fromDate,
    this.toDate,
    this.status = PayoutStatus.all,
    this.sortBy,
    this.sortOrder,
  });

  Map<String, String> toQueryParams() {
    final Map<String, String> params = <String, String>{};
    if (page != null) params['page'] = page.toString();
    if (limit != null) params['limit'] = limit.toString();
    if (range != null && range!.isNotEmpty) params['range'] = range!;
    if (fromDate != null && fromDate!.isNotEmpty) params['fromDate'] = fromDate!;
    if (toDate != null && toDate!.isNotEmpty) params['toDate'] = toDate!;
    if (status != PayoutStatus.all) params['status'] = status.apiValue;
    if (sortBy != null && sortBy!.isNotEmpty) params['sortBy'] = sortBy!;
    if (sortOrder != null && sortOrder!.isNotEmpty) params['sortOrder'] = sortOrder!;
    return params;
  }
}

class PayoutPreviewQueryModel {
  final double amount;
  final String? payoutMethodId;

  const PayoutPreviewQueryModel({required this.amount, this.payoutMethodId});

  Map<String, String> toQueryParams() {
    final Map<String, String> params = <String, String>{
      'amount': amount.toStringAsFixed(amount.truncateToDouble() == amount ? 0 : 2),
    };
    if (payoutMethodId != null && payoutMethodId!.isNotEmpty) {
      params['payoutMethodId'] = payoutMethodId!;
    }
    return params;
  }
}
