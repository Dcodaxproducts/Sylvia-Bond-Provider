import 'package:sylvia_bond_provider/features/settings/data/model/models.dart';
import 'package:sylvia_bond_provider/features/settings/presentation/widgets/hub/settings_item_tile.dart';
import 'package:sylvia_bond_provider/imports.dart';

class SettingsSectionCard extends StatelessWidget {
  final SectionModel section;
  final ValueChanged<ItemModel> onItemTap;

  const SettingsSectionCard({required this.section, required this.onItemTap, super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
          padding: AppPadding.only(left: 2, bottom: 8),
          child: Text(
            section.titleKey.tr,
            style: context.font10.copyWith(color: context.theme.hintColor, fontWeight: FontWeight.w500),
          ),
        ),
        Container(
          key: ValueKey<String>('settings_section_${section.titleKey}'),
          decoration: BoxDecoration(
            color: context.theme.cardColor,
            borderRadius: AppRadius.r16,
            border: Border.all(color: context.theme.dividerColor),
          ),
          child: Column(
            children: <Widget>[
              for (int index = 0; index < section.items.length; index += 1) ...<Widget>[
                SettingsItemTile(item: section.items[index], onTap: () => onItemTap(section.items[index])),
                if (index != section.items.length - 1)
                  Divider(height: 1.sp, indent: 14.sp, endIndent: 14.sp, color: context.theme.dividerColor),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
