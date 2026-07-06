import 'package:sylvia_bond_provider/features/orders/data/enum/assigned_order_status.dart';

class OrderQueryModel {
  final int page;
  final int? limit;
  final AssignedOrderStatus? status;
  final String? search;
  final String? fromDate;
  final String? toDate;
  final String? sortBy;
  final String? sortOrder;

  const OrderQueryModel({
    this.page = 1,
    this.limit,
    this.status,
    this.search,
    this.fromDate,
    this.toDate,
    this.sortBy,
    this.sortOrder,
  });

  Map<String, String> toQueryParams() {
    return <String, String>{
      if (page > 1) 'page': page.toString(),
      if (limit != null) 'limit': limit.toString(),
      if (status != null) 'status': status!.apiValue,
      if (_hasValue(search)) 'search': search!.trim(),
      if (_hasValue(fromDate)) 'fromDate': fromDate!.trim(),
      if (_hasValue(toDate)) 'toDate': toDate!.trim(),
      if (_hasValue(sortBy)) 'sortBy': sortBy!.trim(),
      if (_hasValue(sortOrder)) 'sortOrder': sortOrder!.trim(),
    };
  }

  static bool _hasValue(String? value) => value != null && value.trim().isNotEmpty;
}
