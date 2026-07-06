import 'package:sylvia_bond_provider/features/dashboard/data/model/dashboard_models.dart';
import 'package:sylvia_bond_provider/imports.dart';

class DashboardController extends GetxController implements GetxService {
  static DashboardController get find => Get.find<DashboardController>();

  final List<DashboardNavItemModel> _navItems = DashboardData.navItems;
  List<DashboardNavItemModel> get navItems => _navItems;

  int _selectedNavIndex = 0;
  int get selectedNavIndex => _selectedNavIndex;

  DashboardNavItemModel get selectedNavItem => _navItems[_selectedNavIndex];

  void selectNavItem(int index) {
    if (_selectedNavIndex == index) {
      return;
    }

    _selectedNavIndex = index;
    update();
  }
}
