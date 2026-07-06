import 'package:sylvia_bond_provider/features/dashboard/data/model/dashboard_models.dart';
import 'package:sylvia_bond_provider/features/dashboard/presentation/widgets/navigation/dashboard_bottom_nav_metrics.dart';
import 'package:sylvia_bond_provider/imports.dart';

class DashboardBottomNav extends StatelessWidget {
  final List<DashboardNavItemModel> items;
  final int selectedIndex;
  final ValueChanged<int> onTap;

  const DashboardBottomNav({
    required this.items,
    required this.selectedIndex,
    required this.onTap,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey<String>('dashboard_bottom_nav'),
      height: DashboardBottomNavMetrics.height,
      margin: DashboardBottomNavMetrics.margin(context),
      alignment: Alignment.center,
      padding: EdgeInsets.symmetric(horizontal: 20.sp, vertical: 14.sp),
      decoration: BoxDecoration(
        color: context.theme.colorScheme.onPrimary,
        borderRadius: AppRadius.r100,
        boxShadow: AppColors.primaryShadow,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: List<Widget>.generate(items.length, (int index) {
          return Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (index > 0) SizedBox(width: 20.sp),
              _DashboardBottomNavItem(
                item: items[index],
                isSelected: index == selectedIndex,
                onTap: () => onTap(index),
              ),
            ],
          );
        }),
      ),
    );
  }
}

class _DashboardBottomNavItem extends StatelessWidget {
  final DashboardNavItemModel item;
  final bool isSelected;
  final VoidCallback onTap;

  const _DashboardBottomNavItem({required this.item, required this.isSelected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: Container(
        width: 41.sp,
        height: 41.sp,
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : const Color(0xFFF8F8F8),
          shape: BoxShape.circle,
        ),
        child: Center(
          child: Icon(
            item.icon,
            size: 24.sp,
            color: isSelected ? Colors.white : context.theme.iconTheme.color,
          ),
        ),
      ),
    );
  }
}
