import 'package:sylvia_bond_provider/features/payouts/data/model/chart_point_model.dart';
import 'package:sylvia_bond_provider/features/payouts/data/model/earnings_ledger_model.dart';
import 'package:sylvia_bond_provider/features/payouts/data/model/history_model.dart';
import 'package:sylvia_bond_provider/features/payouts/data/model/method_model.dart';
import 'package:sylvia_bond_provider/features/payouts/data/model/summary_metric_model.dart';

class PayoutData {
  final String totalBalance;
  final String giftCredits;
  final String netEarnings;
  final String pendingPayouts;
  final String availableForPayout;
  final String balanceDeltaKey;
  final List<PayoutSummaryMetricModel> summaryMetrics;
  final List<PayoutChartPointModel> chartPoints;
  final List<EarningsLedgerModel> earningsLedger;
  final List<PayoutMethodModel> methods;
  final List<PayoutHistoryModel> history;

  const PayoutData({
    required this.totalBalance,
    required this.giftCredits,
    required this.netEarnings,
    required this.pendingPayouts,
    required this.availableForPayout,
    required this.balanceDeltaKey,
    required this.summaryMetrics,
    required this.chartPoints,
    required this.earningsLedger,
    required this.methods,
    required this.history,
  });

  PayoutData copyWith({
    String? totalBalance,
    String? giftCredits,
    String? netEarnings,
    String? pendingPayouts,
    String? availableForPayout,
    String? balanceDeltaKey,
    List<PayoutSummaryMetricModel>? summaryMetrics,
    List<PayoutChartPointModel>? chartPoints,
    List<EarningsLedgerModel>? earningsLedger,
    List<PayoutMethodModel>? methods,
    List<PayoutHistoryModel>? history,
  }) {
    return PayoutData(
      totalBalance: totalBalance ?? this.totalBalance,
      giftCredits: giftCredits ?? this.giftCredits,
      netEarnings: netEarnings ?? this.netEarnings,
      pendingPayouts: pendingPayouts ?? this.pendingPayouts,
      availableForPayout: availableForPayout ?? this.availableForPayout,
      balanceDeltaKey: balanceDeltaKey ?? this.balanceDeltaKey,
      summaryMetrics: summaryMetrics ?? this.summaryMetrics,
      chartPoints: chartPoints ?? this.chartPoints,
      earningsLedger: earningsLedger ?? this.earningsLedger,
      methods: methods ?? this.methods,
      history: history ?? this.history,
    );
  }

  factory PayoutData.empty() => const PayoutData(
    totalBalance: r'$0.00',
    giftCredits: r'$0.00',
    netEarnings: r'$0.00',
    pendingPayouts: r'$0.00',
    availableForPayout: r'$0.00',
    balanceDeltaKey: '',
    summaryMetrics: <PayoutSummaryMetricModel>[],
    chartPoints: <PayoutChartPointModel>[],
    earningsLedger: <EarningsLedgerModel>[],
    methods: <PayoutMethodModel>[],
    history: <PayoutHistoryModel>[],
  );
}
