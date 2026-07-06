import 'package:sylvia_bond_provider/features/orders/data/model/models.dart';
import 'package:sylvia_bond_provider/features/orders/presentation/widgets/actions/order_action_sheet.dart';
import 'package:sylvia_bond_provider/imports.dart';

class OrderDetailsHeader extends StatelessWidget {
  final OrderDetailsModel details;

  const OrderDetailsHeader({required this.details, super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        const Expanded(
          child: AppRouteHeader(
            titleKey: 'order_details',
            onBack: AppNav.back,
            backButtonKey: ValueKey<String>('order_details_back_button'),
          ),
        ),
        SizedBox(width: 12.sp),
        IconButton(
          key: const ValueKey<String>('order_details_more_button'),
          onPressed: () => OrderActionSheet.show(orderIdKey: details.idKey, status: details.status),
          icon: Icon(Iconsax.more, color: context.theme.iconTheme.color, size: 22.sp),
        ),
      ],
    );
  }
}
