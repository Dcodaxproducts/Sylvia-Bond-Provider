import 'package:sylvia_bond_provider/features/history/data/enum/history_order_status.dart';

class HistoryExportQueryModel {
  final HistoryOrderStatus? status;
  final String? fromDate;
  final String? toDate;
  final String format;

  const HistoryExportQueryModel({this.status, this.fromDate, this.toDate, this.format = 'CSV'});

  Map<String, String> toQueryParams() {
    return <String, String>{
      if (status != null && status != HistoryOrderStatus.all) 'status': status!.apiValue,
      if (fromDate != null && fromDate!.trim().isNotEmpty) 'fromDate': fromDate!.trim(),
      if (toDate != null && toDate!.trim().isNotEmpty) 'toDate': toDate!.trim(),
      if (format.trim().isNotEmpty) 'format': format.trim(),
    };
  }
}
