import 'package:sylvia_bond_provider/features/refunds/data/model/models.dart';
import 'package:sylvia_bond_provider/features/refunds/presentation/controller/refunds_controller.dart';
import 'package:sylvia_bond_provider/features/refunds/presentation/widgets/detail/refund_detail_actions.dart';
import 'package:sylvia_bond_provider/features/refunds/presentation/widgets/detail/refund_detail_info_card.dart';
import 'package:sylvia_bond_provider/imports.dart';

class RefundRequestDetailScreen extends StatefulWidget {
  final String refundId;

  const RefundRequestDetailScreen({required this.refundId, super.key});

  @override
  State<RefundRequestDetailScreen> createState() => _RefundRequestDetailScreenState();
}

class _RefundRequestDetailScreenState extends State<RefundRequestDetailScreen> {
  @override
  void initState() {
    super.initState();
    RefundsController.find.loadRefundRequest(widget.refundId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: const ValueKey<String>('refund_request_detail_screen'),
      backgroundColor: context.theme.scaffoldBackgroundColor,
      appBar: const AppRouteAppBar(titleKey: 'refund_request_details', onBack: AppNav.back),
      body: GetBuilder<RefundsController>(
        builder: (RefundsController controller) {
          final RefundRequestModel? refund = controller.selectedDetail;
          if (controller.isDetailLoading) {
            return const ScreenInitialShimmer(
              key: ValueKey<String>('refund_request_detail_shimmer'),
              cardCount: 2,
            );
          }

          if (refund == null || refund.id != widget.refundId) {
            return EmptyStateWidget(
              icon: Iconsax.receipt_text,
              title: 'refund_request_not_found',
              subtitle: 'refund_request_not_found_subtitle',
              actionText: 'retry',
              onAction: () => controller.loadRefundRequest(widget.refundId),
            );
          }

          return CustomScrollView(
            slivers: <Widget>[
              SliverPadding(
                padding: AppPadding.screen.copyWith(bottom: 24.sp),
                sliver: SliverList(
                  delegate: SliverChildListDelegate(<Widget>[
                    RefundDetailInfoCard(refund: refund),
                    SizedBox(height: 18.sp),
                    RefundDetailActions(refund: refund),
                  ]),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
