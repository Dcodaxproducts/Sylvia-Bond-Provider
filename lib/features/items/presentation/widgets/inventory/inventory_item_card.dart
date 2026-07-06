import 'package:sylvia_bond_provider/features/items/data/model/models.dart';
import 'package:sylvia_bond_provider/features/items/presentation/controller/items_controller.dart';
import 'package:sylvia_bond_provider/features/items/presentation/view/edit_item_screen.dart';
import 'package:sylvia_bond_provider/imports.dart';

class InventoryItemCard extends StatelessWidget {
  final InventoryItemModel item;

  const InventoryItemCard({required this.item, super.key});

  @override
  Widget build(BuildContext context) {
    return Material(
      key: ValueKey<String>('item_card_${item.titleKey}'),
      color: context.theme.cardColor,
      borderRadius: AppRadius.r16,
      child: InkWell(
        borderRadius: AppRadius.r16,
        onTap: () => AppNav.push(EditItemScreen(itemId: item.id)),
        child: Container(
          padding: AppPadding.only(left: 12, top: 12, right: 12, bottom: 12),
          decoration: BoxDecoration(
            borderRadius: AppRadius.r16,
            border: Border.all(color: context.theme.dividerColor),
          ),
          child: Row(
            children: <Widget>[
              Container(
                width: 56.sp,
                height: 56.sp,
                padding: AppPadding.p8,
                decoration: BoxDecoration(
                  color: item.accentColor.withValues(alpha: 0.12),
                  borderRadius: AppRadius.r16,
                ),
                child: AppImage(
                  url: item.imageUrl,
                  asset: item.imageUrl == null ? item.imageAsset : null,
                  fit: BoxFit.contain,
                ),
              ),
              SizedBox(width: 12.sp),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      item.titleKey.tr,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.font16.copyWith(fontWeight: FontWeight.w600),
                    ),
                    SizedBox(height: 4.sp),
                    Text(
                      item.price,
                      style: context.font12.copyWith(color: AppColors.primary, fontWeight: FontWeight.w600),
                    ),
                    SizedBox(height: 4.sp),
                    Text(item.stockKey.tr, style: context.font12.copyWith(color: context.theme.hintColor)),
                  ],
                ),
              ),
              SizedBox(width: 8.sp),
              SizedBox(
                width: 52.sp,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    SizedBox(
                      width: 48.sp,
                      height: 30.sp,
                      child: FittedBox(
                        fit: BoxFit.contain,
                        child: Switch.adaptive(
                          key: ValueKey<String>('item_switch_${item.titleKey}'),
                          value: item.availability.isActive,
                          onChanged: (bool value) {
                            ItemsController.find.updateItemAvailability(item.id, value);
                          },
                          activeColor: Colors.white,
                          activeTrackColor: AppColors.primary,
                          inactiveThumbColor: Colors.white,
                          inactiveTrackColor: const Color(0xFFE8EEF5),
                        ),
                      ),
                    ),
                    SizedBox(height: 4.sp),
                    Text(
                      item.availability.labelKey.tr,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.font10.copyWith(
                        color: item.availability.labelColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
