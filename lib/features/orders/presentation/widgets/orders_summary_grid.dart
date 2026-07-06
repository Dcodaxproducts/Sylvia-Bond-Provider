import 'package:sylvia_bond_provider/features/orders/data/model/models.dart';
import 'package:sylvia_bond_provider/features/orders/presentation/controller/orders_controller.dart';
import 'package:sylvia_bond_provider/imports.dart';

class OrdersSummaryGrid extends StatelessWidget {
  const OrdersSummaryGrid({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<OrdersController>(
      builder: (OrdersController controller) {
        final List<AssignedOrderSummaryModel> summaries = controller.summaries;

        return Row(
          children: summaries
              .map(
                (AssignedOrderSummaryModel summary) => Expanded(
                  child: Padding(
                    padding: EdgeInsetsDirectional.only(end: summary == summaries.first ? 14.sp : 0),
                    child: Container(
                      height: 112.sp,
                      padding: EdgeInsets.symmetric(horizontal: 16.sp, vertical: 18.sp),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.06),
                        borderRadius: AppRadius.r16,
                        border: Border.all(color: AppColors.primary.withValues(alpha: 0.12)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            summary.titleKey.tr,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.font14.copyWith(
                              color: context.theme.hintColor,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          SizedBox(height: 10.sp),
                          Text(
                            summary.valueKey.tr,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.font22.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              )
              .toList(growable: false),
        );
      },
    );
  }
}
