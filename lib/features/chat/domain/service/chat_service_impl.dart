import 'dart:convert';

import 'package:http/http.dart';
import 'package:sylvia_bond_provider/core/api/api_result.dart';
import 'package:sylvia_bond_provider/features/chat/data/model/models.dart';
import 'package:sylvia_bond_provider/features/chat/data/repository/chat_repo.dart';

import 'chat_service.dart';

class ChatServiceImpl implements ChatService {
  final ChatRepo chatRepo;

  const ChatServiceImpl({required this.chatRepo});

  @override
  Future<List<ChatThreadModel>> getThreads({
    Map<String, String> queryParams = const <String, String>{},
  }) async {
    final ApiResult<Response> result = await chatRepo.getThreads(queryParams);
    if (result case Success<Response>(data: final Response response)) {
      final List<ChatThreadModel>? threads = _threadList(response);
      if (threads != null) return threads;
    }
    return const <ChatThreadModel>[];
  }

  @override
  Future<ChatThreadModel?> createThread({required CreateChatThreadRequestModel request}) async {
    final ApiResult<Response> result = await chatRepo.createThread(request.toJson());
    if (result case Success<Response>(data: final Response response)) {
      final Map<String, dynamic>? data = _dataMap(response);
      if (data != null) return ChatThreadModel.fromJson(data);
    }
    return null;
  }

  @override
  Future<ChatThreadModel?> getThread(String threadId) async {
    final ApiResult<Response> result = await chatRepo.getThread(threadId);
    if (result case Success<Response>(data: final Response response)) {
      final Map<String, dynamic>? data = _dataMap(response);
      if (data != null) return ChatThreadModel.fromJson(data);
    }
    return null;
  }

  @override
  Future<List<ChatMessageModel>> getMessages(
    String threadId, {
    Map<String, String> queryParams = const <String, String>{},
  }) async {
    final ApiResult<Response> result = await chatRepo.getMessages(threadId, queryParams);
    if (result case Success<Response>(data: final Response response)) {
      final List<ChatMessageModel>? messages = _messageList(response);
      if (messages != null) return messages;
    }
    return const <ChatMessageModel>[];
  }

  @override
  Future<ChatMessageModel?> sendMessage({
    required String threadId,
    required SendChatMessageRequestModel request,
  }) async {
    final ApiResult<Response> result = await chatRepo.sendMessage(threadId, request.toJson());
    if (result case Success<Response>(data: final Response response)) {
      final Map<String, dynamic>? data = _dataMap(response);
      if (data != null) return ChatMessageModel.fromJson(data);
    }
    return null;
  }

  @override
  Future<bool> markRead(String threadId) async => await chatRepo.markRead(threadId) is Success<Response>;

  @override
  Future<bool> updateStatus(String threadId, Map<String, dynamic> body) async =>
      await chatRepo.updateStatus(threadId, body) is Success<Response>;

  @override
  Future<List<String>> getQuickReplies() async {
    final ApiResult<Response> result = await chatRepo.getQuickReplies();
    if (result case Success<Response>(data: final Response response)) {
      final Object? data = _data(response);
      if (data is List) return data.map((Object? item) => item.toString()).toList(growable: false);
    }
    return const <String>[];
  }

  List<ChatThreadModel>? _threadList(Response response) {
    final Object? data = _data(response);
    final Object? items = data is Map<String, dynamic> ? data['items'] ?? data['threads'] : data;
    if (items is List) {
      return items.whereType<Map<String, dynamic>>().map(ChatThreadModel.fromJson).toList(growable: false);
    }
    return null;
  }

  List<ChatMessageModel>? _messageList(Response response) {
    final Object? data = _data(response);
    final Object? items = data is Map<String, dynamic> ? data['items'] ?? data['messages'] : data;
    if (items is List) {
      return items.whereType<Map<String, dynamic>>().map(ChatMessageModel.fromJson).toList(growable: false);
    }
    return null;
  }

  Map<String, dynamic>? _dataMap(Response response) {
    final Object? data = _data(response);
    return data is Map<String, dynamic> ? data : null;
  }

  Object? _data(Response response) {
    if (response.body.isEmpty) return null;
    final Object? decoded = jsonDecode(response.body);
    if (decoded is Map<String, dynamic>) return decoded['data'];
    return null;
  }
}
