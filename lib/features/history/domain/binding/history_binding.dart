import 'package:sylvia_bond_provider/features/history/data/repository/history_repo.dart';
import 'package:sylvia_bond_provider/features/history/data/repository/history_repo_impl.dart';
import 'package:sylvia_bond_provider/features/history/domain/service/history_service.dart';
import 'package:sylvia_bond_provider/features/history/domain/service/history_service_impl.dart';
import 'package:sylvia_bond_provider/features/history/presentation/controller/history_controller.dart';
import 'package:sylvia_bond_provider/imports.dart';

class HistoryBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<HistoryRepo>(() => HistoryRepoImpl(apiClient: Get.find()));
    Get.lazyPut<HistoryService>(() => HistoryServiceImpl(historyRepo: Get.find()));
    Get.lazyPut<HistoryController>(() => HistoryController(historyService: Get.find()));
  }
}
