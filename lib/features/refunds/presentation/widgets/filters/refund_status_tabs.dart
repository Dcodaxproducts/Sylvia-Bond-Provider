import 'package:sylvia_bond_provider/features/refunds/data/enum/refund_status.dart';
import 'package:sylvia_bond_provider/features/refunds/presentation/controller/refunds_controller.dart';
import 'package:sylvia_bond_provider/imports.dart';

class RefundStatusTabs extends StatelessWidget {
  const RefundStatusTabs({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<RefundsController>(
      builder: (RefundsController controller) {
        return AppFilterTabs<RefundStatus>(
          keyPrefix: 'refund_filter',
          items: RefundStatus.values
              .map(
                (RefundStatus status) => AppFilterTabItem<RefundStatus>(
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
