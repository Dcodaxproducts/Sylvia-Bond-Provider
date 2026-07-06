import 'package:sylvia_bond_provider/features/chat/data/model/models.dart';
import 'package:sylvia_bond_provider/features/chat/domain/service/chat_service.dart';
import 'package:sylvia_bond_provider/imports.dart';

class ChatController extends GetxController implements GetxService {
  static ChatController get find => Get.find<ChatController>();

  final ChatService chatService;

  ChatController({required this.chatService});

  List<ChatThreadModel> _threads = const <ChatThreadModel>[];
  List<ChatThreadModel> get threads => List<ChatThreadModel>.unmodifiable(_threads);

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _hasLoaded = false;
  bool get hasLoaded => _hasLoaded;

  bool get isInitialLoading => _isLoading && !_hasLoaded;

  bool _isStartingSupportChat = false;
  bool get isStartingSupportChat => _isStartingSupportChat;

  final Set<String> _sendingThreadIds = <String>{};
  bool isSendingMessage(String threadId) => _sendingThreadIds.contains(threadId);

  final Map<String, List<ChatMessageModel>> _localMessagesByThread = <String, List<ChatMessageModel>>{};
  Map<String, List<ChatMessageModel>> get localMessagesByThread =>
      Map<String, List<ChatMessageModel>>.unmodifiable(_localMessagesByThread);

  @override
  void onInit() {
    super.onInit();
    loadThreads();
  }

  Future<void> loadThreads() async {
    _isLoading = true;
    update();

    try {
      _threads = _normalizedThreads(await chatService.getThreads());
    } finally {
      _hasLoaded = true;
      _isLoading = false;
      update();
    }
  }

  Future<String?> startSupportChat({
    String subject = 'Provider support',
    String initialMessage = 'Provider opened support chat from the app.',
    List<String> attachmentUrls = const <String>[],
  }) async {
    if (_isStartingSupportChat) return null;

    _isStartingSupportChat = true;
    update();

    try {
      await loadThreads();
      final ChatThreadModel? reusableThread = _supportThreadForReuse();
      if (reusableThread != null) {
        final ChatThreadModel hydratedThread = await _hydratedThread(reusableThread);
        _upsertThread(hydratedThread);
        return hydratedThread.id;
      }

      final ChatThreadModel? thread = await chatService.createThread(
        request: CreateChatThreadRequestModel(
          subject: subject,
          initialMessage: initialMessage,
          attachmentUrls: attachmentUrls,
        ),
      );
      if (thread == null) {
        AppDialog.showToast('support_action_failed'.tr, type: AppToastType.error);
        return null;
      }

      final ChatThreadModel hydratedThread = await _hydratedThread(thread);
      _upsertThread(hydratedThread);
      return thread.id;
    } finally {
      _isStartingSupportChat = false;
      update();
    }
  }

  ChatThreadModel? _supportThreadForReuse() {
    final List<ChatThreadModel> supportThreads = _threads
        .where((ChatThreadModel thread) => thread.isSupportThread)
        .toList(growable: false);
    return _preferredSupportThread(supportThreads);
  }

  List<ChatThreadModel> _normalizedThreads(List<ChatThreadModel> threads) {
    final List<ChatThreadModel> supportThreads = threads
        .where((ChatThreadModel thread) => thread.isSupportThread)
        .toList(growable: false);
    final ChatThreadModel? preferredSupportThread = _preferredSupportThread(supportThreads);
    if (preferredSupportThread == null) return threads;

    final List<ChatThreadModel> normalizedThreads = <ChatThreadModel>[];
    bool hasInsertedSupportThread = false;
    for (final ChatThreadModel thread in threads) {
      if (thread.isSupportThread) {
        if (!hasInsertedSupportThread) {
          normalizedThreads.add(preferredSupportThread);
          hasInsertedSupportThread = true;
        }
        continue;
      }
      normalizedThreads.add(thread);
    }
    return normalizedThreads;
  }

  ChatThreadModel? _preferredSupportThread(List<ChatThreadModel> supportThreads) {
    if (supportThreads.isEmpty) return null;
    return supportThreads.firstWhereOrNull((ChatThreadModel thread) => thread.hasRealSupportConversation) ??
        supportThreads.first;
  }

  Future<ChatThreadModel> _hydratedThread(ChatThreadModel thread) async {
    final List<ChatMessageModel> messages = await chatService.getMessages(thread.id);
    return thread.copyWith(messages: messages.isEmpty ? thread.messages : messages);
  }

  void _upsertThread(ChatThreadModel thread) {
    _threads = _normalizedThreads(<ChatThreadModel>[
      thread,
      ..._threads.where((ChatThreadModel existingThread) => existingThread.id != thread.id),
    ]);
  }

  ChatThreadModel? chatThreadById(String id) {
    return _threads.firstWhereOrNull((ChatThreadModel thread) => thread.id == id);
  }

  List<ChatMessageModel> messagesFor(String threadId) {
    final ChatThreadModel? thread = chatThreadById(threadId);
    final List<ChatMessageModel> threadMessages = thread?.messages ?? const <ChatMessageModel>[];
    final Set<String> threadMessageIds = threadMessages.map((ChatMessageModel message) => message.id).toSet();
    final List<ChatMessageModel> localMessages =
        _localMessagesByThread[threadId] ?? const <ChatMessageModel>[];
    return <ChatMessageModel>[
      ...threadMessages,
      ...localMessages.where((ChatMessageModel message) => !threadMessageIds.contains(message.id)),
    ];
  }

  Future<bool> sendMessage(String threadId, String message) async {
    final String trimmedMessage = message.trim();
    if (trimmedMessage.isEmpty || isSendingMessage(threadId)) {
      return false;
    }

    _sendingThreadIds.add(threadId);
    update();

    try {
      final ChatMessageModel? sent = await chatService.sendMessage(
        threadId: threadId,
        request: SendChatMessageRequestModel(body: trimmedMessage),
      );
      if (sent == null) {
        return false;
      }

      final List<ChatMessageModel> messages = _localMessagesByThread[threadId] ?? <ChatMessageModel>[];
      _localMessagesByThread[threadId] = <ChatMessageModel>[...messages, sent.copyWith(fromProvider: true)];
      return true;
    } finally {
      _sendingThreadIds.remove(threadId);
      update();
    }
  }
}
