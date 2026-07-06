import 'package:sylvia_bond_provider/features/payouts/presentation/controller/payouts_controller.dart';
import 'package:sylvia_bond_provider/features/payouts/presentation/view/payout_history_screen.dart';
import 'package:sylvia_bond_provider/imports.dart';

class PayoutResultCard extends StatelessWidget {
  const PayoutResultCard({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<PayoutsController>(
      builder: (PayoutsController controller) {
        return Container(
          padding: AppPadding.p24,
          decoration: BoxDecoration(
            color: context.theme.cardColor,
            borderRadius: AppRadius.r24,
            border: Border.all(color: context.theme.dividerColor),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Container(
                width: 78.sp,
                height: 78.sp,
                decoration: const BoxDecoration(color: Color(0xFFDFF8E8), shape: BoxShape.circle),
                child: Icon(Iconsax.tick_circle, color: const Color(0xFF16A34A), size: 42.sp),
              ),
              SizedBox(height: 22.sp),
              Text('payout_requested'.tr, style: context.font20.copyWith(fontWeight: FontWeight.w600)),
              SizedBox(height: 10.sp),
              Text(
                'payout_requested_body'.tr,
                textAlign: TextAlign.center,
                style: context.font14.copyWith(
                  color: context.theme.hintColor,
                  fontWeight: FontWeight.w400,
                  height: 1.35,
                ),
              ),
              SizedBox(height: 20.sp),
              Text(
                controller.lastRequestedAmount,
                style: context.font24.copyWith(color: AppColors.primary, fontWeight: FontWeight.w600),
              ),
              SizedBox(height: 20.sp),
              Container(
                padding: AppPadding.p16,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.06),
                  borderRadius: AppRadius.r16,
                  border: Border.all(color: AppColors.primary.withValues(alpha: 0.12)),
                ),
                child: Row(
                  children: <Widget>[
                    Icon(Iconsax.bank, color: AppColors.primary, size: 22.sp),
                    SizedBox(width: 12.sp),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            controller.selectedMethod.titleKey.tr,
                            style: context.font14.copyWith(fontWeight: FontWeight.w600),
                          ),
                          SizedBox(height: 4.sp),
                          Text(
                            'two_three_business_days'.tr,
                            style: context.font12.copyWith(
                              color: context.theme.hintColor,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 24.sp),
              SizedBox(
                width: double.infinity,
                height: 48.sp,
                child: const PrimaryButton(text: 'done', onPressed: AppNav.back),
              ),
              TextButton(
                onPressed: () => AppNav.push(const PayoutHistoryScreen()),
                child: Text('view_payout_history'.tr),
              ),
            ],
          ),
        );
      },
    );
  }
}
