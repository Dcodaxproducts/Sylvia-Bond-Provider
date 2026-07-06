enum HistoryAnalyticsRange {
  today('today', 'TODAY', 'DAILY'),
  thisWeek('this_week', 'THIS_WEEK', 'WEEKLY'),
  thisMonth('this_month', 'THIS_MONTH', 'MONTHLY');

  const HistoryAnalyticsRange(this.labelKey, this.performanceRange, this.revenueRange);

  final String labelKey;
  final String performanceRange;
  final String revenueRange;
}
