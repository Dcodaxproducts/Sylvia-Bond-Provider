import 'package:sylvia_bond_provider/features/refunds/data/model/models.dart';
import 'package:sylvia_bond_provider/features/refunds/presentation/widgets/list/refund_customer_avatar.dart';
import 'package:sylvia_bond_provider/features/refunds/presentation/widgets/list/refund_status_badge.dart';
import 'package:sylvia_bond_provider/imports.dart';

class RefundDetailInfoCard extends StatelessWidget {
  final RefundRequestModel refund;

  const RefundDetailInfoCard({required this.refund, super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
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
                      style: context.font16.copyWith(fontWeight: FontWeight.w500),
                    ),
                    SizedBox(height: 4.sp),
                    Text(
                      refund.customer.email.isEmpty ? '#${refund.orderNumber}' : refund.customer.email,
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
              RefundStatusBadge(status: refund.status),
            ],
          ),
          SizedBox(height: 18.sp),
          _RefundDetailRow(labelKey: 'order_number', value: '#${refund.orderNumber}'),
          _RefundDetailRow(labelKey: 'requested_amount', value: refund.amountText),
          _RefundDetailRow(labelKey: 'requested_on', value: refund.createdAtText),
          SizedBox(height: 12.sp),
          Text(
            'customer_reason'.tr,
            style: context.font12.copyWith(color: context.theme.hintColor, fontWeight: FontWeight.w400),
          ),
          SizedBox(height: 8.sp),
          Text(
            refund.customerReason.isEmpty ? 'not_available'.tr : refund.customerReason,
            style: context.font14.copyWith(fontWeight: FontWeight.w400, height: 1.45),
          ),
        ],
      ),
    );
  }
}

class _RefundDetailRow extends StatelessWidget {
  final String labelKey;
  final String value;

  const _RefundDetailRow({required this.labelKey, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 10.sp),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Text(
              labelKey.tr,
              style: context.font12.copyWith(color: context.theme.hintColor, fontWeight: FontWeight.w400),
            ),
          ),
          SizedBox(width: 12.sp),
          Flexible(
            child: Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.end,
              style: context.font12.copyWith(fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}
