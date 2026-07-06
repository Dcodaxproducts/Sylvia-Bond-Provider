import 'package:sylvia_bond_provider/features/ratings/data/enum/review_status.dart';
import 'package:sylvia_bond_provider/features/ratings/presentation/controller/ratings_controller.dart';
import 'package:sylvia_bond_provider/imports.dart';

class ReviewFilterRow extends StatelessWidget {
  const ReviewFilterRow({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<RatingsController>(
      autoRemove: false,
      builder: (RatingsController controller) {
        return AppFilterTabs<ReviewStatus>(
          keyPrefix: 'review_filter',
          items: ReviewStatus.values
              .map(
                (ReviewStatus status) => AppFilterTabItem<ReviewStatus>(
                  value: status,
                  labelKey: status.labelKey,
                  keyId: status.name,
                ),
              )
              .toList(growable: false),
          selectedValue: controller.selectedFilter,
          onChanged: controller.selectFilter,
        );
      },
    );
  }
}
