import 'package:sylvia_bond_provider/features/ratings/data/enum/review_status.dart';
import 'package:sylvia_bond_provider/imports.dart';

class ReviewStatusBadge extends StatelessWidget {
  final ReviewStatus status;

  const ReviewStatusBadge({required this.status, super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.sp, vertical: 4.sp),
      decoration: BoxDecoration(color: status.backgroundColor, borderRadius: AppRadius.r100),
      child: Text(
        status.badgeLabelKey.tr,
        style: context.font8.copyWith(color: status.foregroundColor, fontWeight: FontWeight.w600),
      ),
    );
  }
}
