import 'package:sylvia_bond_provider/features/notifications/data/repository/notifications_repo.dart';
import 'package:sylvia_bond_provider/features/notifications/data/repository/notifications_repo_impl.dart';
import 'package:sylvia_bond_provider/features/notifications/domain/service/notifications_service.dart';
import 'package:sylvia_bond_provider/features/notifications/domain/service/notifications_service_impl.dart';
import 'package:sylvia_bond_provider/features/notifications/presentation/controller/notifications_controller.dart';
import 'package:sylvia_bond_provider/imports.dart';

class NotificationsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<NotificationsRepo>(() => NotificationsRepoImpl(apiClient: Get.find()));
    Get.lazyPut<NotificationsService>(() => NotificationsServiceImpl(notificationsRepo: Get.find()));
    Get.lazyPut<NotificationsController>(() => NotificationsController(notificationsService: Get.find()));
  }
}
