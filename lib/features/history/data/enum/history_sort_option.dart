enum HistorySortOption {
  newest('newest', 'createdAt', 'DESC'),
  oldest('oldest', 'createdAt', 'ASC'),
  amountDesc('amount_high_to_low', 'amount', 'DESC'),
  amountAsc('amount_low_to_high', 'amount', 'ASC'),
  status('status', 'status', 'ASC');

  const HistorySortOption(this.labelKey, this.sortBy, this.sortOrder);

  final String labelKey;
  final String sortBy;
  final String sortOrder;
}
