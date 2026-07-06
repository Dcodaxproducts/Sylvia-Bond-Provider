import 'package:sylvia_bond_provider/features/payouts/data/model/models.dart';
import 'package:sylvia_bond_provider/features/payouts/presentation/widgets/shared/payout_outlined_card.dart';
import 'package:sylvia_bond_provider/imports.dart';

class PayoutMethodDetailCard extends StatelessWidget {
  final PayoutMethodModel method;

  const PayoutMethodDetailCard({required this.method, super.key});

  @override
  Widget build(BuildContext context) {
    return PayoutOutlinedCard(
      padding: AppPadding.p16,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 46.sp,
                height: 46.sp,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.10),
                  borderRadius: AppRadius.r12,
                ),
                child: Icon(method.type.icon, color: AppColors.primary, size: 24.sp),
              ),
              SizedBox(width: 14.sp),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(method.titleKey.tr, style: context.font16.copyWith(fontWeight: FontWeight.w600)),
                    SizedBox(height: 4.sp),
                    Text(
                      method.subtitleKey.tr,
                      style: context.font12.copyWith(color: context.theme.hintColor),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 18.sp),
          _DetailRow(labelKey: 'account_holder', value: method.accountHolderName),
          SizedBox(height: 10.sp),
          _DetailRow(labelKey: 'bank_name', value: method.bankNameKey.tr),
          SizedBox(height: 10.sp),
          _DetailRow(labelKey: 'status', value: method.isActive ? 'active'.tr : 'inactive'.tr),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String labelKey;
  final String value;

  const _DetailRow({required this.labelKey, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          child: Text(labelKey.tr, style: context.font12.copyWith(color: context.theme.hintColor)),
        ),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: context.font12.copyWith(fontWeight: FontWeight.w500),
          ),
        ),
      ],
    );
  }
}
