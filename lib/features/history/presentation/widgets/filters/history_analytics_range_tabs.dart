import 'package:sylvia_bond_provider/features/history/data/enum/history_analytics_range.dart';
import 'package:sylvia_bond_provider/features/history/presentation/controller/history_controller.dart';
import 'package:sylvia_bond_provider/imports.dart';

class HistoryAnalyticsRangeTabs extends StatelessWidget {
  const HistoryAnalyticsRangeTabs({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<HistoryController>(
      autoRemove: false,
      builder: (HistoryController controller) {
        return AppFilterTabs<HistoryAnalyticsRange>(
          key: const ValueKey<String>('history_analytics_range_tabs'),
          keyPrefix: 'history_analytics_range',
          items: HistoryAnalyticsRange.values
              .map(
                (HistoryAnalyticsRange range) => AppFilterTabItem<HistoryAnalyticsRange>(
                  value: range,
                  labelKey: range.labelKey,
                  keyId: range.name,
                ),
              )
              .toList(growable: false),
          selectedValue: controller.selectedAnalyticsRange,
          onChanged: HistoryController.find.selectAnalyticsRange,
        );
      },
    );
  }
}
