import 'package:sylvia_bond_provider/features/history/data/enum/history_order_status.dart';
import 'package:sylvia_bond_provider/features/history/presentation/controller/history_controller.dart';
import 'package:sylvia_bond_provider/imports.dart';

class HistoryStatusFilterTabs extends StatelessWidget {
  const HistoryStatusFilterTabs({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<HistoryController>(
      autoRemove: false,
      builder: (HistoryController controller) {
        return AppFilterTabs<HistoryOrderStatus>(
          keyPrefix: 'history_status',
          items: HistoryOrderStatus.values
              .map(
                (HistoryOrderStatus status) => AppFilterTabItem<HistoryOrderStatus>(
                  value: status,
                  labelKey: status.labelKey,
                  keyId: status.name,
                ),
              )
              .toList(growable: false),
          selectedValue: controller.selectedStatus,
          onChanged: controller.selectStatus,
        );
      },
    );
  }
}
