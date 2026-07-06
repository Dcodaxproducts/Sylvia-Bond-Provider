import 'package:sylvia_bond_provider/features/dashboard/presentation/controller/dashboard_controller.dart';
import 'package:sylvia_bond_provider/imports.dart';

class DashboardBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<DashboardController>(() => DashboardController());
  }
}
