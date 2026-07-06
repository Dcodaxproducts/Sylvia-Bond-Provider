import 'package:sylvia_bond_provider/features/payouts/data/model/models.dart';
import 'package:sylvia_bond_provider/imports.dart';

class EarningsBalanceCard extends StatelessWidget {
  final PayoutData data;
  final VoidCallback? onAddFunds;

  const EarningsBalanceCard({required this.data, this.onAddFunds, super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: AppPadding.p24,
      decoration: BoxDecoration(color: AppColors.primary, borderRadius: AppRadius.r16),
      child: Stack(
        children: <Widget>[
          PositionedDirectional(
            top: -16.sp,
            end: -12.sp,
            child: Icon(Iconsax.wallet_money, size: 96.sp, color: Colors.white.withValues(alpha: 0.10)),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'total_balance'.tr,
                style: context.font16.copyWith(color: Colors.white, fontWeight: FontWeight.w500),
              ),
              SizedBox(height: 8.sp),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(
                        data.totalBalance,
                        style: context.font30.copyWith(color: Colors.white, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                  SizedBox(width: 8.sp),
                  Padding(
                    padding: EdgeInsets.only(bottom: 4.sp),
                    child: Text(
                      'usd'.tr,
                      style: context.font14.copyWith(color: Colors.white, fontWeight: FontWeight.w400),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 28.sp),
              Row(
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'gift_credits'.tr,
                          style: context.font12.copyWith(color: Colors.white, fontWeight: FontWeight.w500),
                        ),
                        SizedBox(height: 6.sp),
                        Text(
                          data.giftCredits,
                          style: context.font20.copyWith(color: Colors.white, fontWeight: FontWeight.w400),
                        ),
                      ],
                    ),
                  ),
                  if (onAddFunds != null)
                    SizedBox(
                      height: 40.sp,
                      child: TextButton.icon(
                        onPressed: onAddFunds,
                        style: ButtonStyle(
                          padding: WidgetStatePropertyAll(
                            EdgeInsets.symmetric(horizontal: 16.sp, vertical: 8.sp),
                          ),
                          backgroundColor: const WidgetStatePropertyAll(Colors.white),
                          foregroundColor: const WidgetStatePropertyAll(Color(0xFF202124)),
                          shape: WidgetStatePropertyAll(AppRadius.r8Shape),
                        ),
                        icon: Icon(Iconsax.add, size: 18.sp),
                        label: Text(
                          'add_funds'.tr,
                          style: context.font14.copyWith(
                            fontWeight: FontWeight.w500,
                            color: const Color(0xFF202124),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
