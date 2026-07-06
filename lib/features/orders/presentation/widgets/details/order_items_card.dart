import 'package:sylvia_bond_provider/features/orders/data/model/models.dart';
import 'package:sylvia_bond_provider/imports.dart';

class OrderItemsCard extends StatelessWidget {
  final OrderDetailsModel details;

  const OrderItemsCard({required this.details, super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey<String>('order_items_card'),
      padding: AppPadding.p16,
      decoration: BoxDecoration(
        color: context.theme.cardColor,
        borderRadius: AppRadius.r16,
        border: Border.all(color: context.theme.dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text('items_count_3'.tr, style: context.font14.copyWith(fontWeight: FontWeight.w500)),
          SizedBox(height: 16.sp),
          for (OrderDetailItemModel item in details.items) ...<Widget>[
            OrderDetailItemTile(item: item),
            if (item != details.items.last)
              Padding(
                padding: EdgeInsets.symmetric(vertical: 12.sp),
                child: Divider(height: 1.sp, color: context.theme.dividerColor.withValues(alpha: 0.45)),
              ),
          ],
          SizedBox(height: 18.sp),
          OrderTotalRow(labelKey: 'subtotal', amount: details.subtotal),
          SizedBox(height: 10.sp),
          OrderTotalRow(labelKey: 'shipping', amount: details.shipping),
          SizedBox(height: 18.sp),
          Row(
            children: <Widget>[
              Expanded(
                child: Text('total_amount'.tr, style: context.font16.copyWith(fontWeight: FontWeight.w600)),
              ),
              Text(
                details.total,
                style: context.font18.copyWith(color: AppColors.primary, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class OrderDetailItemTile extends StatelessWidget {
  final OrderDetailItemModel item;

  const OrderDetailItemTile({required this.item, super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        _OrderDetailItemVisual(item: item),
        SizedBox(width: 12.sp),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                item.titleKey.tr,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.font14.copyWith(fontWeight: FontWeight.w500),
              ),
              SizedBox(height: 3.sp),
              Text(
                item.subtitleKey.tr,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.font12.copyWith(color: const Color(0xFF64748B), fontWeight: FontWeight.w400),
              ),
              SizedBox(height: 5.sp),
              Text(
                item.quantityKey.tr,
                style: context.font12.copyWith(color: const Color(0xFF64748B), fontWeight: FontWeight.w400),
              ),
            ],
          ),
        ),
        SizedBox(width: 8.sp),
        Text(item.amount, style: context.font14.copyWith(fontWeight: FontWeight.w600)),
      ],
    );
  }
}

class _OrderDetailItemVisual extends StatelessWidget {
  final OrderDetailItemModel item;

  const _OrderDetailItemVisual({required this.item});

  @override
  Widget build(BuildContext context) {
    if (item.imageUrl != null) {
      return AppImage(url: item.imageUrl, width: 56.sp, height: 56.sp, borderRadius: AppRadius.r12);
    }
    return Container(
      width: 56.sp,
      height: 56.sp,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.10),
        borderRadius: AppRadius.r12,
      ),
      child: Text(
        _initials,
        style: context.font14.copyWith(color: AppColors.primary, fontWeight: FontWeight.w600),
      ),
    );
  }

  String get _initials {
    final List<String> parts = item.titleKey
        .replaceAll('_', ' ')
        .split(RegExp(r'\s+'))
        .where((String part) => part.isNotEmpty)
        .toList(growable: false);
    if (parts.isEmpty) return 'IT';
    if (parts.length == 1) return parts.first.characters.take(2).toString().toUpperCase();
    return '${parts.first.characters.first}${parts.last.characters.first}'.toUpperCase();
  }
}

class OrderTotalRow extends StatelessWidget {
  final String labelKey;
  final String amount;

  const OrderTotalRow({required this.labelKey, required this.amount, super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          child: Text(
            labelKey.tr,
            style: context.font12.copyWith(color: const Color(0xFF64748B), fontWeight: FontWeight.w400),
          ),
        ),
        Text(
          amount,
          style: context.font12.copyWith(color: const Color(0xFF64748B), fontWeight: FontWeight.w500),
        ),
      ],
    );
  }
}
