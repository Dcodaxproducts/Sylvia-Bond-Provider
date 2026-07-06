import 'package:sylvia_bond_provider/features/payouts/data/model/models.dart';
import 'package:sylvia_bond_provider/features/payouts/presentation/controller/payouts_controller.dart';
import 'package:sylvia_bond_provider/features/payouts/presentation/view/add_payout_method_screen.dart';
import 'package:sylvia_bond_provider/features/payouts/presentation/view/payout_method_detail_screen.dart';
import 'package:sylvia_bond_provider/features/payouts/presentation/widgets/methods/payout_method_tile.dart';
import 'package:sylvia_bond_provider/features/payouts/presentation/widgets/methods/secure_payout_notice.dart';
import 'package:sylvia_bond_provider/features/payouts/presentation/widgets/shared/payout_outlined_card.dart';
import 'package:sylvia_bond_provider/features/payouts/presentation/widgets/shared/payout_route_scaffold.dart';
import 'package:sylvia_bond_provider/imports.dart';

class PayoutMethodsScreen extends StatelessWidget {
  const PayoutMethodsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<PayoutsController>(
      builder: (PayoutsController controller) {
        return PayoutRouteScaffold(
          screenKey: const ValueKey<String>('payout_methods_screen'),
          titleKey: 'payment_method',
          children: controller.isInitialLoading
              ? const <Widget>[
                  InitialLoadingSkeleton(
                    key: ValueKey<String>('payout_methods_initial_shimmer'),
                    cardCount: 4,
                  ),
                ]
              : <Widget>[
                  Text('primary_method'.tr, style: context.font12.copyWith(color: context.theme.hintColor)),
                  SizedBox(height: 10.sp),
                  PayoutMethodTile(
                    method: controller.selectedMethod,
                    selected: true,
                    onTap: () =>
                        AppNav.push(PayoutMethodDetailScreen(methodId: controller.selectedMethod.id)),
                  ),
                  SizedBox(height: 18.sp),
                  Text(
                    'available_methods'.tr,
                    style: context.font12.copyWith(color: context.theme.hintColor),
                  ),
                  SizedBox(height: 10.sp),
                  for (PayoutMethodModel method in controller.data.methods.where(
                    (PayoutMethodModel method) => method.id != controller.selectedMethodId,
                  )) ...<Widget>[
                    PayoutMethodTile(
                      method: method,
                      selected: method.id == controller.selectedMethodId,
                      onTap: () => AppNav.push(PayoutMethodDetailScreen(methodId: method.id)),
                    ),
                    SizedBox(height: 12.sp),
                  ],
                  PayoutOutlinedCard(
                    padding: AppPadding.p16,
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius: AppRadius.r16,
                        onTap: () => AppNav.push(const AddPayoutMethodScreen()),
                        child: Row(
                          children: <Widget>[
                            Container(
                              width: 42.sp,
                              height: 42.sp,
                              decoration: BoxDecoration(
                                color: AppColors.primary.withValues(alpha: 0.10),
                                borderRadius: AppRadius.r12,
                              ),
                              child: Icon(Iconsax.add_circle, color: AppColors.primary, size: 22.sp),
                            ),
                            SizedBox(width: 14.sp),
                            Expanded(
                              child: Text(
                                'add_method'.tr,
                                style: context.font14.copyWith(fontWeight: FontWeight.w500),
                              ),
                            ),
                            Icon(Iconsax.arrow_right_3, size: 20.sp, color: context.theme.hintColor),
                          ],
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 18.sp),
                  const SecurePayoutNotice(),
                ],
        );
      },
    );
  }
}
