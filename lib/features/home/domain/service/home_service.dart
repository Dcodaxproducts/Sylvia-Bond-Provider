import 'package:sylvia_bond_provider/features/home/data/model/models.dart';

abstract class HomeService {
  Future<HomeDashboardModel> getDashboard();
}
