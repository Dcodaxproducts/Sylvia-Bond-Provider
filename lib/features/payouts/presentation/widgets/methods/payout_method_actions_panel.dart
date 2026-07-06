import 'package:sylvia_bond_provider/features/payouts/data/model/models.dart';
import 'package:sylvia_bond_provider/features/payouts/presentation/controller/payouts_controller.dart';
import 'package:sylvia_bond_provider/imports.dart';

class PayoutMethodActionsPanel extends StatelessWidget {
  final PayoutMethodModel method;

  const PayoutMethodActionsPanel({required this.method, super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<PayoutsController>(
      builder: (PayoutsController controller) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            PrimaryButton(
              key: const ValueKey<String>('payout_method_set_default_button'),
              text: 'set_as_default',
              isLoading: controller.isPayoutMethodActionLoading,
              onPressed: method.id.isEmpty ? null : () async => controller.makePayoutMethodDefault(method.id),
            ),
            SizedBox(height: 12.sp),
            PrimaryOutlineButton(
              key: const ValueKey<String>('payout_method_verify_button'),
              text: 'verify'.tr,
              isLoading: controller.isPayoutMethodActionLoading,
              onPressed: method.id.isEmpty ? null : () async => controller.verifySavedPayoutMethod(method.id),
            ),
            SizedBox(height: 12.sp),
            PrimaryOutlineButton(
              key: const ValueKey<String>('payout_method_deactivate_button'),
              text: method.isActive ? 'deactivate'.tr : 'activate'.tr,
              isLoading: controller.isPayoutMethodActionLoading,
              onPressed: method.id.isEmpty
                  ? null
                  : () async => controller.updateSavedPayoutMethod(id: method.id, isActive: !method.isActive),
            ),
            SizedBox(height: 12.sp),
            TextButton(
              key: const ValueKey<String>('payout_method_delete_button'),
              onPressed: method.id.isEmpty
                  ? null
                  : () async {
                      final bool deleted = await controller.deleteSavedPayoutMethod(method.id);
                      if (deleted) {
                        AppNav.back();
                      }
                    },
              child: Text('delete_method'.tr, style: context.font14.copyWith(color: const Color(0xFFEF4444))),
            ),
          ],
        );
      },
    );
  }
}
