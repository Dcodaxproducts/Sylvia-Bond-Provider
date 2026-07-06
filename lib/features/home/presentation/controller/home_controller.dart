import 'package:sylvia_bond_provider/features/home/data/model/models.dart';
import 'package:sylvia_bond_provider/features/home/domain/service/home_service.dart';
import 'package:sylvia_bond_provider/imports.dart';

class HomeController extends GetxController implements GetxService {
  final HomeService homeService;

  HomeController({required this.homeService});

  static HomeController get find => Get.find<HomeController>();

  HomeDashboardModel _dashboard = HomeDashboardModel.empty();
  HomeDashboardModel get dashboard => _dashboard;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _hasLoaded = false;
  bool get hasLoaded => _hasLoaded;

  bool get isInitialLoading => _isLoading && !_hasLoaded;

  @override
  void onInit() {
    super.onInit();
    loadDashboard();
  }

  Future<void> loadDashboard() async {
    _isLoading = true;
    update();
    try {
      _dashboard = await homeService.getDashboard();
    } finally {
      _hasLoaded = true;
      _isLoading = false;
      update();
    }
  }
}
