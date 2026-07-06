import 'package:sylvia_bond_provider/features/orders/data/model/models.dart';
import 'package:sylvia_bond_provider/features/orders/presentation/controller/orders_controller.dart';
import 'package:sylvia_bond_provider/features/orders/presentation/widgets/actions/order_action_sheet.dart';
import 'package:sylvia_bond_provider/features/orders/presentation/widgets/details/order_checklist_card.dart';
import 'package:sylvia_bond_provider/features/orders/presentation/widgets/details/order_fulfillment_card.dart';
import 'package:sylvia_bond_provider/features/orders/presentation/widgets/details/order_items_card.dart';
import 'package:sylvia_bond_provider/features/orders/presentation/widgets/details/order_summary_card.dart';
import 'package:sylvia_bond_provider/features/orders/presentation/widgets/details/order_timeline_card.dart';
import 'package:sylvia_bond_provider/imports.dart';

class OrderDetailsScreen extends StatefulWidget {
  final String orderIdKey;

  const OrderDetailsScreen({required this.orderIdKey, super.key});

  @override
  State<OrderDetailsScreen> createState() => _OrderDetailsScreenState();
}

class _OrderDetailsScreenState extends State<OrderDetailsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final OrdersController controller = OrdersController.find;
    final OrderDetailsModel? details = await controller.loadOrderDetails(widget.orderIdKey);
    final String checklistId = details?.id.isNotEmpty == true ? details!.id : widget.orderIdKey;
    await controller.loadChecklist(checklistId);
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<OrdersController>(
      builder: (OrdersController controller) {
        if (controller.isInitialLoading) {
          return Scaffold(
            key: const ValueKey<String>('order_details_screen'),
            backgroundColor: context.theme.scaffoldBackgroundColor,
            body: const SafeArea(
              child: ScreenInitialShimmer(
                key: ValueKey<String>('order_details_initial_shimmer'),
                cardCount: 4,
              ),
            ),
          );
        }

        final OrderDetailsModel? details = controller.orderDetails(widget.orderIdKey);
        if (details == null) {
          return Scaffold(
            key: const ValueKey<String>('order_details_screen'),
            backgroundColor: context.theme.scaffoldBackgroundColor,
            appBar: const AppRouteAppBar(
              titleKey: 'order_details',
              onBack: AppNav.back,
              backButtonKey: ValueKey<String>('order_details_back_button'),
            ),
            body: SafeArea(
              child: Padding(
                padding: AppPadding.screen,
                child: ErrorStateWidget(message: 'order_not_found', onRetry: _load),
              ),
            ),
          );
        }

        return Scaffold(
          key: const ValueKey<String>('order_details_screen'),
          backgroundColor: context.theme.scaffoldBackgroundColor,
          appBar: AppRouteAppBar(
            titleKey: 'order_details',
            onBack: AppNav.back,
            backButtonKey: const ValueKey<String>('order_details_back_button'),
            actions: <Widget>[
              IconButton(
                key: const ValueKey<String>('order_details_more_button'),
                onPressed: () => OrderActionSheet.show(orderIdKey: details.idKey, status: details.status),
                icon: Icon(Iconsax.more, color: context.theme.iconTheme.color, size: 22.sp),
              ),
            ],
          ),
          body: CustomScrollView(
            slivers: <Widget>[
              SliverPadding(
                padding: AppPadding.screen.copyWith(bottom: 28.sp),
                sliver: SliverList(
                  delegate: SliverChildListDelegate(<Widget>[
                    OrderSummaryCard(details: details),
                    SizedBox(height: 12.sp),
                    OrderFulfillmentCard(details: details),
                    SizedBox(height: 14.sp),
                    OrderTimelineCard(steps: details.timeline),
                    SizedBox(height: 14.sp),
                    OrderChecklistCard(details: details),
                    SizedBox(height: 14.sp),
                    OrderItemsCard(details: details),
                  ]),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
