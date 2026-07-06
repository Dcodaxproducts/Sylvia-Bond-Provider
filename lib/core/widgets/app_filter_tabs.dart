import 'package:sylvia_bond_provider/imports.dart';

class AppFilterTabItem<T> {
  final T value;
  final String labelKey;
  final String keyId;

  const AppFilterTabItem({required this.value, required this.labelKey, required this.keyId});
}

class AppFilterTabs<T> extends StatelessWidget {
  final String keyPrefix;
  final List<AppFilterTabItem<T>> items;
  final T selectedValue;
  final ValueChanged<T> onChanged;

  const AppFilterTabs({
    required this.keyPrefix,
    required this.items,
    required this.selectedValue,
    required this.onChanged,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: <Widget>[
          for (int index = 0; index < items.length; index += 1) ...<Widget>[
            _AppFilterTabChip<T>(
              keyPrefix: keyPrefix,
              item: items[index],
              isSelected: items[index].value == selectedValue,
              onChanged: onChanged,
            ),
            if (index != items.length - 1) SizedBox(width: 8.sp),
          ],
        ],
      ),
    );
  }
}

class _AppFilterTabChip<T> extends StatelessWidget {
  final String keyPrefix;
  final AppFilterTabItem<T> item;
  final bool isSelected;
  final ValueChanged<T> onChanged;

  const _AppFilterTabChip({
    required this.keyPrefix,
    required this.item,
    required this.isSelected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40.sp,
      child: ChoiceChip(
        key: ValueKey<String>('${keyPrefix}_${item.keyId}'),
        selected: isSelected,
        showCheckmark: false,
        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
        visualDensity: VisualDensity.compact,
        labelPadding: EdgeInsets.symmetric(horizontal: 12.sp),
        padding: EdgeInsets.symmetric(horizontal: 4.sp, vertical: 6.sp),
        selectedColor: AppColors.primary,
        backgroundColor: context.theme.cardColor,
        side: BorderSide(color: isSelected ? AppColors.primary : context.theme.dividerColor, width: 1.sp),
        shape: AppRadius.r12Shape,
        onSelected: (bool selected) {
          if (!selected) return;
          onChanged(item.value);
        },
        label: Text(
          item.labelKey.tr,
          style: context.font12.copyWith(
            color: isSelected ? context.theme.colorScheme.onPrimary : context.theme.hintColor,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
