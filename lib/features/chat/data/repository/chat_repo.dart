import 'package:http/http.dart';
import 'package:sylvia_bond_provider/core/api/api_result.dart';

abstract class ChatRepo {
  Future<ApiResult<Response>> getThreads(Map<String, String> queryParams);

  Future<ApiResult<Response>> createThread(Map<String, dynamic> body);

  Future<ApiResult<Response>> getThread(String threadId);

  Future<ApiResult<Response>> getMessages(String threadId, Map<String, String> queryParams);

  Future<ApiResult<Response>> sendMessage(String threadId, Map<String, dynamic> body);

  Future<ApiResult<Response>> markRead(String threadId);

  Future<ApiResult<Response>> updateStatus(String threadId, Map<String, dynamic> body);

  Future<ApiResult<Response>> getQuickReplies();
}
