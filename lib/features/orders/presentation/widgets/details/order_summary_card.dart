import 'package:sylvia_bond_provider/features/orders/data/model/models.dart';
import 'package:sylvia_bond_provider/features/orders/presentation/widgets/order_status_badge.dart';
import 'package:sylvia_bond_provider/imports.dart';

class OrderSummaryCard extends StatelessWidget {
  final OrderDetailsModel details;

  const OrderSummaryCard({required this.details, super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey<String>('order_details_summary_card'),
      padding: AppPadding.p16,
      decoration: BoxDecoration(
        color: context.theme.cardColor,
        borderRadius: AppRadius.r16,
        border: Border.all(color: context.theme.dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  details.idKey.tr,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.font18.copyWith(fontWeight: FontWeight.w500),
                ),
              ),
              OrderStatusBadge(status: details.status),
            ],
          ),
          SizedBox(height: 4.sp),
          Text(
            details.placedAtKey.tr,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.font12.copyWith(color: context.theme.hintColor, fontWeight: FontWeight.w400),
          ),
          SizedBox(height: 16.sp),
          Divider(height: 1.sp, color: context.theme.dividerColor.withValues(alpha: 0.55)),
          SizedBox(height: 16.sp),
          Row(
            children: <Widget>[
              Container(
                width: 38.sp,
                height: 38.sp,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.08),
                  borderRadius: AppRadius.r100,
                ),
                child: Icon(Iconsax.user, size: 19.sp, color: AppColors.primary),
              ),
              SizedBox(width: 12.sp),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      details.customer.nameKey.tr,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.font14.copyWith(fontWeight: FontWeight.w500),
                    ),
                    SizedBox(height: 2.sp),
                    Text(
                      details.customer.metaKey.tr,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.font12.copyWith(
                        color: const Color(0xFF64748B),
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
