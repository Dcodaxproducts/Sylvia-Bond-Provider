import 'package:sylvia_bond_provider/features/history/data/enum/history_order_status.dart';

class HistoryQueryModel {
  final int? page;
  final int? limit;
  final HistoryOrderStatus? status;
  final String? search;
  final String? fromDate;
  final String? toDate;
  final String? sortBy;
  final String? sortOrder;

  const HistoryQueryModel({
    this.page,
    this.limit,
    this.status,
    this.search,
    this.fromDate,
    this.toDate,
    this.sortBy,
    this.sortOrder,
  });

  bool get hasActiveFilters {
    return (status != null && status != HistoryOrderStatus.all) ||
        (search != null && search!.trim().isNotEmpty) ||
        (fromDate != null && fromDate!.trim().isNotEmpty) ||
        (toDate != null && toDate!.trim().isNotEmpty) ||
        (sortBy != null && sortBy!.trim().isNotEmpty) ||
        (sortOrder != null && sortOrder!.trim().isNotEmpty);
  }

  Map<String, String> toQueryParams() {
    return <String, String>{
      if (page != null) 'page': page.toString(),
      if (limit != null) 'limit': limit.toString(),
      if (status != null && status != HistoryOrderStatus.all) 'status': status!.apiValue,
      if (search != null && search!.trim().isNotEmpty) 'search': search!.trim(),
      if (fromDate != null && fromDate!.trim().isNotEmpty) 'fromDate': fromDate!.trim(),
      if (toDate != null && toDate!.trim().isNotEmpty) 'toDate': toDate!.trim(),
      if (sortBy != null && sortBy!.trim().isNotEmpty) 'sortBy': sortBy!.trim(),
      if (sortOrder != null && sortOrder!.trim().isNotEmpty) 'sortOrder': sortOrder!.trim(),
    };
  }
}
