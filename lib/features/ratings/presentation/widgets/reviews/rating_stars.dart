import 'package:sylvia_bond_provider/imports.dart';

class RatingStars extends StatelessWidget {
  final int rating;
  final double size;

  const RatingStars({required this.rating, this.size = 18, super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List<Widget>.generate(5, (int index) {
        final bool filled = index < rating;
        return Icon(filled ? Iconsax.star1 : Iconsax.star, size: size.sp, color: AppColors.primary);
      }),
    );
  }
}
