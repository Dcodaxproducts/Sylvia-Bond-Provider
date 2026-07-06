class PayoutSummaryMetricModel {
  final String titleKey;
  final String amount;
  final String subtitleKey;
  final bool highlightAmount;

  const PayoutSummaryMetricModel({
    required this.titleKey,
    required this.amount,
    required this.subtitleKey,
    this.highlightAmount = false,
  });

  PayoutSummaryMetricModel copyWith({
    String? titleKey,
    String? amount,
    String? subtitleKey,
    bool? highlightAmount,
  }) {
    return PayoutSummaryMetricModel(
      titleKey: titleKey ?? this.titleKey,
      amount: amount ?? this.amount,
      subtitleKey: subtitleKey ?? this.subtitleKey,
      highlightAmount: highlightAmount ?? this.highlightAmount,
    );
  }
}
