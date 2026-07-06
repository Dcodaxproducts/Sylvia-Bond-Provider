import 'package:sylvia_bond_provider/features/refunds/data/model/models.dart';
import 'package:sylvia_bond_provider/features/refunds/presentation/widgets/list/refund_customer_avatar.dart';
import 'package:sylvia_bond_provider/features/refunds/presentation/widgets/list/refund_status_badge.dart';
import 'package:sylvia_bond_provider/imports.dart';

class RefundRequestCard extends StatelessWidget {
  final RefundRequestModel refund;
  final VoidCallback onTap;

  const RefundRequestCard({required this.refund, required this.onTap, super.key});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.transparent,
      child: InkWell(
        borderRadius: AppRadius.r16,
        onTap: onTap,
        child: Container(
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
                  RefundCustomerAvatar(customer: refund.customer),
                  SizedBox(width: 12.sp),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          refund.customer.name.isEmpty ? 'customer'.tr : refund.customer.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.font14.copyWith(fontWeight: FontWeight.w500),
                        ),
                        SizedBox(height: 4.sp),
                        Text(
                          '#${refund.orderNumber} • ${refund.createdAtText}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.font12.copyWith(
                            color: context.theme.hintColor,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 12.sp),
                  Text(refund.amountText, style: context.font14.copyWith(fontWeight: FontWeight.w600)),
                ],
              ),
              SizedBox(height: 14.sp),
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      refund.customerReason,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: context.font12.copyWith(
                        color: context.theme.hintColor,
                        fontWeight: FontWeight.w400,
                        height: 1.35,
                      ),
                    ),
                  ),
                  SizedBox(width: 12.sp),
                  RefundStatusBadge(status: refund.status),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
