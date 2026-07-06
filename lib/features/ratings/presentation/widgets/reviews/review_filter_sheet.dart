import 'package:sylvia_bond_provider/features/ratings/data/model/models.dart';
import 'package:sylvia_bond_provider/features/ratings/presentation/controller/ratings_controller.dart';
import 'package:sylvia_bond_provider/imports.dart';

class ReviewFilterSheet extends StatelessWidget {
  const ReviewFilterSheet({super.key});

  static Future<T?> show<T>() {
    return showModalBottomSheet<T>(context: Get.context!, builder: (_) => const ReviewFilterSheet());
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: AppPadding.p16,
        child: GetBuilder<RatingsController>(
          autoRemove: false,
          builder: (RatingsController controller) {
            return Column(
              key: const ValueKey<String>('review_filter_sheet'),
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Center(
                  child: Container(
                    width: 40.sp,
                    height: 5.sp,
                    decoration: BoxDecoration(color: context.theme.dividerColor, borderRadius: AppRadius.r4),
                  ),
                ),
                SizedBox(height: 18.sp),
                Text('filter_reviews'.tr, style: context.font18.copyWith(fontWeight: FontWeight.w600)),
                SizedBox(height: 12.sp),
                for (final ReviewFilterOptionModel option in controller.data.filterOptions)
                  _ReviewFilterTile(option: option),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _ReviewFilterTile extends StatelessWidget {
  final ReviewFilterOptionModel option;

  const _ReviewFilterTile({required this.option});

  @override
  Widget build(BuildContext context) {
    final RatingsController controller = RatingsController.find;
    final bool selected = controller.selectedFilter == option.status;

    return ListTile(
      key: ValueKey<String>('review_filter_${option.key}'),
      contentPadding: EdgeInsets.zero,
      title: Text(option.label.tr, style: context.font14.copyWith(fontWeight: FontWeight.w400)),
      trailing: selected ? Icon(Iconsax.tick_circle, color: AppColors.primary, size: 20.sp) : null,
      onTap: () async {
        await controller.selectFilter(option.status);
        AppNav.back();
      },
    );
  }
}
