import 'package:sylvia_bond_provider/imports.dart';

enum ReviewStatus {
  all('all_reviews', 'all_reviews', 'ALL', null, AppColors.primary, Color(0xFFF2E6F7)),
  newReview('new_reviews', 'new_badge', 'WITHOUT_RESPONSE', false, Color(0xFFDC2626), Color(0xFFFFE4E6)),
  replied('replied', 'replied', 'WITH_RESPONSE', true, Color(0xFF16A34A), Color(0xFFE4F8EC));

  const ReviewStatus(
    this.labelKey,
    this.badgeLabelKey,
    this.apiValue,
    this.hasResponse,
    this.foregroundColor,
    this.backgroundColor,
  );

  final String labelKey;
  final String badgeLabelKey;
  final String apiValue;
  final bool? hasResponse;
  final Color foregroundColor;
  final Color backgroundColor;
}
