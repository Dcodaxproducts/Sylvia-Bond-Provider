import 'package:sylvia_bond_provider/imports.dart';

class OrderItemAvatarRow extends StatelessWidget {
  final List<String> imageUrls;
  final int extraItemsCount;
  final String primaryItemKey;

  const OrderItemAvatarRow({
    required this.imageUrls,
    required this.extraItemsCount,
    required this.primaryItemKey,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final List<Widget> avatars = imageUrls
        .take(2)
        .map(
          (String imageUrl) => Align(
            widthFactor: 0.78,
            child: Container(
              width: 42.sp,
              height: 42.sp,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: context.theme.cardColor,
                shape: BoxShape.circle,
                border: Border.all(color: context.theme.scaffoldBackgroundColor, width: 2.sp),
              ),
              child: AppImage(url: imageUrl, fit: BoxFit.cover),
            ),
          ),
        )
        .toList(growable: true);

    if (avatars.isEmpty) {
      avatars.add(Align(widthFactor: 0.78, child: _OrderItemInitialAvatar(primaryItemKey: primaryItemKey)));
    }

    if (extraItemsCount > 0) {
      avatars.add(
        Align(
          widthFactor: 0.78,
          child: Container(
            width: 42.sp,
            height: 42.sp,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: context.theme.scaffoldBackgroundColor,
              shape: BoxShape.circle,
              border: Border.all(color: context.theme.scaffoldBackgroundColor, width: 2.sp),
            ),
            child: Text('+$extraItemsCount', style: context.font12.copyWith(fontWeight: FontWeight.w600)),
          ),
        ),
      );
    }

    return Row(
      children: <Widget>[
        ...avatars,
        if (primaryItemKey != 'multiple_items') ...<Widget>[
          SizedBox(width: 12.sp),
          Expanded(
            child: Text(
              primaryItemKey.tr,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.font12.copyWith(color: context.theme.hintColor, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ],
    );
  }
}

class _OrderItemInitialAvatar extends StatelessWidget {
  final String primaryItemKey;

  const _OrderItemInitialAvatar({required this.primaryItemKey});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 42.sp,
      height: 42.sp,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.10),
        shape: BoxShape.circle,
        border: Border.all(color: context.theme.scaffoldBackgroundColor, width: 2.sp),
      ),
      child: Text(
        _initials,
        style: context.font12.copyWith(color: AppColors.primary, fontWeight: FontWeight.w600),
      ),
    );
  }

  String get _initials {
    final List<String> parts = primaryItemKey
        .replaceAll('_', ' ')
        .split(RegExp(r'\s+'))
        .where((String part) => part.isNotEmpty)
        .toList(growable: false);
    if (parts.isEmpty) return 'IT';
    if (parts.length == 1) return parts.first.characters.take(2).toString().toUpperCase();
    return '${parts.first.characters.first}${parts.last.characters.first}'.toUpperCase();
  }
}
