import 'package:sylvia_bond_provider/features/documents/data/repository/documents_repo.dart';
import 'package:sylvia_bond_provider/features/documents/data/repository/documents_repo_impl.dart';
import 'package:sylvia_bond_provider/features/documents/domain/service/documents_service.dart';
import 'package:sylvia_bond_provider/features/documents/domain/service/documents_service_impl.dart';
import 'package:sylvia_bond_provider/features/documents/presentation/controller/documents_controller.dart';
import 'package:sylvia_bond_provider/imports.dart';

class DocumentsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<DocumentsRepo>(() => DocumentsRepoImpl(apiClient: Get.find()));
    Get.lazyPut<DocumentsService>(() => DocumentsServiceImpl(documentsRepo: Get.find()));
    Get.lazyPut<DocumentsController>(() => DocumentsController(documentsService: Get.find()));
  }
}
