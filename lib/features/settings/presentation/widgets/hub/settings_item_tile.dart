import 'package:sylvia_bond_provider/features/settings/data/model/models.dart';
import 'package:sylvia_bond_provider/imports.dart';

class SettingsItemTile extends StatelessWidget {
  final ItemModel item;
  final VoidCallback? onTap;

  const SettingsItemTile({required this.item, this.onTap, super.key});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.transparent,
      child: InkWell(
        key: ValueKey<String>('settings_item_${item.id}'),
        onTap: onTap,
        child: Padding(
          padding: AppPadding.only(left: 14, top: 11, right: 12, bottom: 11),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(item.titleKey.tr, style: context.font12.copyWith(fontWeight: FontWeight.w500)),
                    SizedBox(height: 3.sp),
                    Text(
                      item.subtitleKey.tr,
                      style: context.font10.copyWith(
                        color: context.theme.hintColor,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Iconsax.arrow_right_3, size: 17.sp, color: context.theme.hintColor),
            ],
          ),
        ),
      ),
    );
  }
}
