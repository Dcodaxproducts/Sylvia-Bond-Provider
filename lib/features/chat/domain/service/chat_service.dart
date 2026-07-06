import 'package:sylvia_bond_provider/features/chat/data/model/models.dart';

abstract class ChatService {
  Future<List<ChatThreadModel>> getThreads({Map<String, String> queryParams = const <String, String>{}});

  Future<ChatThreadModel?> createThread({required CreateChatThreadRequestModel request});

  Future<ChatThreadModel?> getThread(String threadId);

  Future<List<ChatMessageModel>> getMessages(
    String threadId, {
    Map<String, String> queryParams = const <String, String>{},
  });

  Future<ChatMessageModel?> sendMessage({
    required String threadId,
    required SendChatMessageRequestModel request,
  });

  Future<bool> markRead(String threadId);

  Future<bool> updateStatus(String threadId, Map<String, dynamic> body);

  Future<List<String>> getQuickReplies();
}
