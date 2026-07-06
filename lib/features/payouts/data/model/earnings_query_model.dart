class EarningsQueryModel {
  final String? range;
  final String? fromDate;
  final String? toDate;

  const EarningsQueryModel({this.range, this.fromDate, this.toDate});

  Map<String, String> toQueryParams() {
    final Map<String, String> params = <String, String>{};
    if (range != null && range!.isNotEmpty) params['range'] = range!;
    if (fromDate != null && fromDate!.isNotEmpty) params['fromDate'] = fromDate!;
    if (toDate != null && toDate!.isNotEmpty) params['toDate'] = toDate!;
    return params;
  }
}

class EarningsChartQueryModel {
  final String? range;
  final String? fromDate;
  final String? toDate;

  const EarningsChartQueryModel({this.range, this.fromDate, this.toDate});

  Map<String, String> toQueryParams() {
    final Map<String, String> params = <String, String>{};
    if (range != null && range!.isNotEmpty) params['range'] = range!;
    if (fromDate != null && fromDate!.isNotEmpty) params['fromDate'] = fromDate!;
    if (toDate != null && toDate!.isNotEmpty) params['toDate'] = toDate!;
    return params;
  }
}

class EarningsLedgerQueryModel {
  final String? range;
  final String? fromDate;
  final String? toDate;
  final int? page;
  final int? limit;
  final String? type;
  final String? status;

  const EarningsLedgerQueryModel({
    this.range,
    this.fromDate,
    this.toDate,
    this.page,
    this.limit,
    this.type,
    this.status,
  });

  Map<String, String> toQueryParams() {
    final Map<String, String> params = <String, String>{};
    if (range != null && range!.isNotEmpty) params['range'] = range!;
    if (fromDate != null && fromDate!.isNotEmpty) params['fromDate'] = fromDate!;
    if (toDate != null && toDate!.isNotEmpty) params['toDate'] = toDate!;
    if (page != null) params['page'] = page.toString();
    if (limit != null) params['limit'] = limit.toString();
    if (type != null && type!.isNotEmpty) params['type'] = type!;
    if (status != null && status!.isNotEmpty) params['status'] = status!;
    return params;
  }
}
