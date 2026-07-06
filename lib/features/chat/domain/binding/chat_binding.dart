import 'package:sylvia_bond_provider/features/chat/data/repository/chat_repo.dart';
import 'package:sylvia_bond_provider/features/chat/data/repository/chat_repo_impl.dart';
import 'package:sylvia_bond_provider/features/chat/domain/service/chat_service.dart';
import 'package:sylvia_bond_provider/features/chat/domain/service/chat_service_impl.dart';
import 'package:sylvia_bond_provider/features/chat/presentation/controller/chat_controller.dart';
import 'package:sylvia_bond_provider/imports.dart';

class ChatBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ChatRepo>(() => ChatRepoImpl(apiClient: Get.find()));
    Get.lazyPut<ChatService>(() => ChatServiceImpl(chatRepo: Get.find()));
    Get.lazyPut<ChatController>(() => ChatController(chatService: Get.find()));
  }
}
