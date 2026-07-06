import 'package:sylvia_bond_provider/features/ratings/data/repository/ratings_repo.dart';
import 'package:sylvia_bond_provider/features/ratings/data/repository/ratings_repo_impl.dart';
import 'package:sylvia_bond_provider/features/ratings/domain/service/ratings_service.dart';
import 'package:sylvia_bond_provider/features/ratings/domain/service/ratings_service_impl.dart';
import 'package:sylvia_bond_provider/features/ratings/presentation/controller/ratings_controller.dart';
import 'package:sylvia_bond_provider/imports.dart';

class RatingsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<RatingsRepo>(() => RatingsRepoImpl(apiClient: Get.find()));
    Get.lazyPut<RatingsService>(() => RatingsServiceImpl(ratingsRepo: Get.find()));
    Get.lazyPut<RatingsController>(() => RatingsController(ratingsService: Get.find()));
  }
}
