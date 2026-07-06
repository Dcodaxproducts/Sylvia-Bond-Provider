import '../enum/refund_status.dart';

class RefundQueryModel {
  final int? page;
  final int limit;
  final RefundStatus status;
  final String? search;
  final String? fromDate;
  final String? toDate;
  final String? sortBy;
  final String? sortOrder;

  const RefundQueryModel({
    this.page,
    this.limit = 10,
    this.status = RefundStatus.all,
    this.search,
    this.fromDate,
    this.toDate,
    this.sortBy,
    this.sortOrder,
  });

  Map<String, String> toQueryParams() {
    final Map<String, String> params = <String, String>{'limit': limit.toString()};

    if (page != null) {
      params['page'] = page.toString();
    }
    if (status != RefundStatus.all) {
      params['status'] = status.apiValue;
    }
    _addOptional(params, 'search', search);
    _addOptional(params, 'fromDate', fromDate);
    _addOptional(params, 'toDate', toDate);
    _addOptional(params, 'sortBy', sortBy);
    _addOptional(params, 'sortOrder', sortOrder);
    return params;
  }
}

void _addOptional(Map<String, String> params, String key, String? value) {
  final String normalized = value?.trim() ?? '';
  if (normalized.isNotEmpty) {
    params[key] = normalized;
  }
}
