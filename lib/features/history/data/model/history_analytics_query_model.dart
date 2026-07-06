class HistoryAnalyticsQueryModel {
  final String? range;
  final String? fromDate;
  final String? toDate;

  const HistoryAnalyticsQueryModel({this.range, this.fromDate, this.toDate});

  Map<String, String> toQueryParams() {
    return <String, String>{
      if (range != null && range!.trim().isNotEmpty) 'range': range!.trim(),
      if (fromDate != null && fromDate!.trim().isNotEmpty) 'fromDate': fromDate!.trim(),
      if (toDate != null && toDate!.trim().isNotEmpty) 'toDate': toDate!.trim(),
    };
  }
}
