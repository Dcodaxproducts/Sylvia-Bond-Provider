import 'package:http/http.dart';
import 'package:sylvia_bond_provider/core/api/api_client.dart';
import 'package:sylvia_bond_provider/core/api/api_result.dart';
import 'package:sylvia_bond_provider/core/utils/endpoints.dart';

import 'chat_repo.dart';

class ChatRepoImpl implements ChatRepo {
  final ApiClient apiClient;

  const ChatRepoImpl({required this.apiClient});

  @override
  Future<ApiResult<Response>> getThreads(Map<String, String> queryParams) async =>
      await apiClient.get(Endpoints.chats, queryParams: queryParams);

  @override
  Future<ApiResult<Response>> createThread(Map<String, dynamic> body) async =>
      await apiClient.post(Endpoints.chatThreads, body);

  @override
  Future<ApiResult<Response>> getThread(String threadId) async =>
      await apiClient.get('${Endpoints.chatThreads}/$threadId');

  @override
  Future<ApiResult<Response>> getMessages(String threadId, Map<String, String> queryParams) async =>
      await apiClient.get('${Endpoints.chatThreads}/$threadId/messages', queryParams: queryParams);

  @override
  Future<ApiResult<Response>> sendMessage(String threadId, Map<String, dynamic> body) async =>
      await apiClient.post('${Endpoints.chatThreads}/$threadId/messages', body);

  @override
  Future<ApiResult<Response>> markRead(String threadId) async =>
      await apiClient.patch('${Endpoints.chatThreads}/$threadId/read', <String, dynamic>{});

  @override
  Future<ApiResult<Response>> updateStatus(String threadId, Map<String, dynamic> body) async =>
      await apiClient.patch('${Endpoints.chatThreads}/$threadId/status', body);

  @override
  Future<ApiResult<Response>> getQuickReplies() async => await apiClient.get(Endpoints.chatQuickReplies);
}
