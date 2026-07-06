import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:iconsax/iconsax.dart';
import 'package:sylvia_bond_provider/core/api/api_client.dart';
import 'package:sylvia_bond_provider/core/api/api_result.dart';
import 'package:sylvia_bond_provider/core/utils/endpoints.dart';
import 'package:sylvia_bond_provider/core/widgets/textfield.dart';
import 'package:sylvia_bond_provider/features/auth/data/model/models.dart';
import 'package:sylvia_bond_provider/features/auth/domain/service/auth_service.dart';
import 'package:sylvia_bond_provider/features/auth/presentation/controller/auth_controller.dart';
import 'package:sylvia_bond_provider/features/chat/data/model/models.dart';
import 'package:sylvia_bond_provider/features/chat/domain/binding/chat_binding.dart';
import 'package:sylvia_bond_provider/features/chat/presentation/view/chat_threads_screen.dart';
import 'package:sylvia_bond_provider/features/chat/presentation/view/customer_chat_screen.dart';
import 'package:sylvia_bond_provider/features/profile/data/model/models.dart';
import 'package:sylvia_bond_provider/features/profile/domain/service/profile_service.dart';
import 'package:sylvia_bond_provider/features/profile/presentation/controller/profile_controller.dart';
import 'package:sylvia_bond_provider/features/settings/domain/binding/settings_binding.dart';
import 'package:sylvia_bond_provider/features/settings/presentation/view/settings_screen.dart';
import 'package:sylvia_bond_provider/features/support/domain/binding/support_binding.dart';
import 'package:sylvia_bond_provider/features/support/presentation/controller/support_controller.dart';
import 'package:sylvia_bond_provider/features/support/presentation/view/contact_support_screen.dart';
import 'package:sylvia_bond_provider/features/support/presentation/view/help_center_screen.dart';
import 'package:toastification/toastification.dart';
import 'package:url_launcher_platform_interface/link.dart';
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

void main() {
  final TestWidgetsFlutterBinding binding = TestWidgetsFlutterBinding.ensureInitialized();
  late _SupportApiClient apiClient;
  late _RecordingUrlLauncher urlLauncher;

  setUp(() {
    binding.window.physicalSizeTestValue = const Size(375, 812);
    binding.window.devicePixelRatioTestValue = 1.0;
    Get.reset();
    Get.testMode = true;
    apiClient = _SupportApiClient();
    urlLauncher = _RecordingUrlLauncher();
    UrlLauncherPlatform.instance = urlLauncher;
    Get.lazyPut<ApiClient>(() => apiClient);
    Get.lazyPut<AuthController>(() => AuthController(authService: _NoopAuthService()));
    Get.lazyPut<ProfileController>(() => ProfileController(profileService: const _NoopProfileService()));
    SettingsBinding().dependencies();
    ChatBinding().dependencies();
    SupportBinding().dependencies();
  });

  tearDown(() {
    binding.window.clearPhysicalSizeTestValue();
    binding.window.clearDevicePixelRatioTestValue();
    Get.testMode = false;
    Get.reset();
  });

  test('support feature owns help and contact behavior outside Settings', () {
    final List<String> expectedFiles = <String>[
      'lib/features/support/data/model/models.dart',
      'lib/features/support/data/model/support_option_model.dart',
      'lib/features/support/data/repository/support_repo.dart',
      'lib/features/support/data/repository/support_repo_impl.dart',
      'lib/features/support/domain/service/support_service.dart',
      'lib/features/support/domain/service/support_service_impl.dart',
      'lib/features/support/domain/binding/support_binding.dart',
      'lib/features/support/presentation/controller/support_controller.dart',
      'lib/features/support/presentation/view/help_center_screen.dart',
      'lib/features/support/presentation/view/contact_support_screen.dart',
    ];

    for (final String path in expectedFiles) {
      expect(File(path).existsSync(), isTrue, reason: '$path should exist');
    }

    final String settingsSource = File(
      'lib/features/settings/presentation/view/settings_screen.dart',
    ).readAsStringSync();
    final String supportControllerSource = File(
      'lib/features/support/presentation/controller/support_controller.dart',
    ).readAsStringSync();
    final String contactFormSource = File(
      'lib/features/support/presentation/widgets/contact/support_contact_form.dart',
    ).readAsStringSync();

    expect(settingsSource, contains("case 'help_center':"));
    expect(settingsSource, contains('AppNav.push(const HelpCenterScreen())'));
    expect(settingsSource, contains("case 'contact_us':"));
    expect(settingsSource, contains('AppNav.push(const ContactSupportScreen())'));
    expect(supportControllerSource, contains('final SupportService supportService'));
    expect(supportControllerSource, isNot(contains('TextEditingController')));
    expect(contactFormSource, isNot(contains('message_sent')));
    expect(contactFormSource, contains('SupportController.find.openEmailDraft'));
  });

  test('support controller exposes static help topics and contact actions', () {
    final SupportController controller = SupportController.find;

    expect(controller.helpTopics.length, 4);
    expect(controller.contactOptions.map((option) => option.id), <String>['call', 'chat', 'email']);
  });

  testWidgets('settings routes help center and contact support without dummy submit', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (BuildContext context, Widget? child) {
          return const ToastificationWrapper(child: GetMaterialApp(home: SettingsScreen()));
        },
      ),
    );
    await tester.pump();

    final Finder settingsScroll = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey<String>('settings_item_help_center')),
      400,
      scrollable: settingsScroll,
    );
    await tester.ensureVisible(find.byKey(const ValueKey<String>('settings_item_help_center')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey<String>('settings_item_help_center')));
    await tester.pumpAndSettle();
    expect(find.byType(HelpCenterScreen), findsOneWidget);
    expect(find.text('help_center'), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('help_topic_account_approval')), findsOneWidget);

    await tester.tap(find.byIcon(Iconsax.arrow_left_2).first);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey<String>('settings_item_contact_us')),
      400,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(find.byKey(const ValueKey<String>('settings_item_contact_us')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey<String>('settings_item_contact_us')));
    await tester.pumpAndSettle();
    expect(find.byType(ContactSupportScreen), findsOneWidget);
    expect(find.text('contact_support'), findsOneWidget);
    expect(find.text('send_message'), findsOneWidget);
    expect(find.byType(CustomTextField), findsNWidgets(2));

    await tester.enterText(find.byType(TextFormField).at(0), 'Payout question');
    await tester.enterText(find.byType(TextFormField).at(1), 'Please review my pending payout.');
    await tester.ensureVisible(find.text('send_message'));
    await tester.tap(find.text('send_message'));
    await tester.pumpAndSettle();

    expect(urlLauncher.launchedUrls.single, startsWith('mailto:support@sylviabond.com'));
    expect(urlLauncher.launchedUrls.single, contains('subject=Payout%20question'));
    expect(urlLauncher.launchedUrls.single, contains('body=Please%20review%20my%20pending%20payout.'));
    expect(find.text('message_sent'), findsNothing);
  });

  testWidgets('contact support live chat creates SUPPORT_CHAT thread', (WidgetTester tester) async {
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (BuildContext context, Widget? child) {
          return const ToastificationWrapper(child: GetMaterialApp(home: ContactSupportScreen()));
        },
      ),
    );
    await tester.pump();

    await tester.tap(find.byKey(const ValueKey<String>('support_option_chat')));
    await tester.pumpAndSettle();

    expect(apiClient.postRequests.single.url, Endpoints.chatThreads);
    expect(apiClient.postRequests.single.body, <String, dynamic>{
      'threadType': 'SUPPORT_CHAT',
      'sourceType': 'SUPPORT',
      'subject': 'Provider support',
      'initialMessage': 'Provider opened support chat from the app.',
      'createIfMissing': true,
    });
    expect(find.byType(CustomerChatScreen), findsOneWidget);
    expect(find.text('support_chat'), findsOneWidget);
  });

  test('participant chat messages belong to the provider side in provider app', () {
    final ChatMessageModel message = ChatMessageModel.fromJson(<String, dynamic>{
      'id': 'participant_message_1',
      'body': 'Provider message from live API',
      'messageType': 'TEXT',
      'senderType': 'PARTICIPANT',
      'sender': <String, dynamic>{'role': 'PARTICIPANT'},
      'createdAt': '2026-07-03T07:11:35.112Z',
    });

    expect(message.fromProvider, isTrue);
  });

  testWidgets('contact support reuses support thread that already has real messages', (
    WidgetTester tester,
  ) async {
    apiClient.threadList = <Map<String, dynamic>>[
      apiClient.threadListItem(
        id: 'support_thread_empty_latest',
        lastBody: 'Provider opened support chat from the app.',
        lastMessageAt: '2026-07-03T07:11:44.222Z',
      ),
      apiClient.threadListItem(
        id: 'support_thread_with_messages',
        lastBody: 'Hii',
        lastMessageAt: '2026-07-03T07:08:21.375Z',
      ),
    ];
    apiClient.threadMessagesByThreadId = <String, List<Map<String, dynamic>>>{
      'support_thread_with_messages': <Map<String, dynamic>>[
        <String, dynamic>{
          'id': 'real_message_1',
          'body': 'Hii',
          'messageType': 'TEXT',
          'senderType': 'PARTICIPANT',
          'sender': <String, dynamic>{'role': 'PARTICIPANT'},
          'createdAt': '2026-07-03T07:08:21.375Z',
        },
      ],
    };

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (BuildContext context, Widget? child) {
          return const ToastificationWrapper(child: GetMaterialApp(home: ContactSupportScreen()));
        },
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey<String>('support_option_chat')));
    await tester.pumpAndSettle();

    expect(
      apiClient.postRequests.where((_PostRequest request) => request.url == Endpoints.chatThreads),
      isEmpty,
    );
    expect(apiClient.getRequests, contains('${Endpoints.chatThreads}/support_thread_with_messages/messages'));
    expect(find.byType(CustomerChatScreen), findsOneWidget);
    expect(find.text('Hii'), findsOneWidget);
  });

  testWidgets('chat list collapses duplicate support threads to the real support conversation', (
    WidgetTester tester,
  ) async {
    apiClient.threadList = <Map<String, dynamic>>[
      apiClient.threadListItem(
        id: 'support_thread_empty_latest',
        lastBody: 'Provider opened support chat from the app.',
        lastMessageAt: '2026-07-03T07:11:44.222Z',
      ),
      apiClient.threadListItem(
        id: 'support_thread_with_messages',
        lastBody: 'Hii',
        lastMessageAt: '2026-07-03T07:08:21.375Z',
      ),
    ];

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (BuildContext context, Widget? child) {
          return const ToastificationWrapper(child: GetMaterialApp(home: ChatThreadsScreen()));
        },
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('support_chat'), findsOneWidget);
    expect(find.text('support_team_active'), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('chat_thread_support_thread_empty_latest')), findsNothing);
    expect(find.byKey(const ValueKey<String>('chat_thread_support_thread_with_messages')), findsOneWidget);
    expect(
      find.byKey(const ValueKey<String>('chat_thread_avatar_support_thread_with_messages')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey<String>('chat_thread_online_dot_support_thread_with_messages')),
      findsOneWidget,
    );
  });

  testWidgets('contact support live chat shows loading while server creates thread', (
    WidgetTester tester,
  ) async {
    apiClient.chatThreadCompleter = Completer<ApiResult<http.Response>>();

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (BuildContext context, Widget? child) {
          return const ToastificationWrapper(child: GetMaterialApp(home: ContactSupportScreen()));
        },
      ),
    );
    await tester.pump();

    await tester.tap(find.byKey(const ValueKey<String>('support_option_chat')));
    await tester.pump();

    expect(find.byKey(const ValueKey<String>('support_option_chat_loading')), findsOneWidget);
    expect(find.byType(CustomerChatScreen), findsNothing);

    apiClient.chatThreadCompleter!.complete(apiClient.chatThreadResponse());
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey<String>('support_option_chat_loading')), findsNothing);
    expect(find.byType(CustomerChatScreen), findsOneWidget);
  });

  testWidgets('support chat loads previous messages when opened again', (WidgetTester tester) async {
    apiClient.threadMessages = <Map<String, dynamic>>[
      <String, dynamic>{
        'id': 'previous_message_1',
        'body': 'Previous support reply',
        'messageType': 'TEXT',
        'senderRole': 'SUPPORT',
        'createdAt': '2026-07-03T06:00:00.000Z',
      },
    ];

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (BuildContext context, Widget? child) {
          return const ToastificationWrapper(child: GetMaterialApp(home: ContactSupportScreen()));
        },
      ),
    );
    await tester.pump();

    await tester.tap(find.byKey(const ValueKey<String>('support_option_chat')));
    await tester.pumpAndSettle();

    expect(apiClient.getRequests, contains('${Endpoints.chatThreads}/support_thread_1/messages'));
    expect(find.text('Previous support reply'), findsOneWidget);
  });

  testWidgets('support chat send shows loading and keeps provider message on provider side', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (BuildContext context, Widget? child) {
          return const ToastificationWrapper(child: GetMaterialApp(home: ContactSupportScreen()));
        },
      ),
    );
    await tester.pump();

    await tester.tap(find.byKey(const ValueKey<String>('support_option_chat')));
    await tester.pumpAndSettle();

    apiClient.sendMessageCompleter = Completer<ApiResult<http.Response>>();
    await tester.enterText(find.byType(TextFormField), 'Hello support');
    await tester.tap(find.byKey(const ValueKey<String>('chat_send_button')));
    await tester.pump();

    expect(find.byKey(const ValueKey<String>('chat_send_loading')), findsOneWidget);

    apiClient.sendMessageCompleter!.complete(
      apiClient.messageResponse(body: 'Hello support', senderRole: 'CUSTOMER'),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey<String>('chat_send_loading')), findsNothing);
    expect(find.text('Hello support'), findsOneWidget);
    final Align bubbleAlign = tester.widget<Align>(
      find.ancestor(of: find.text('Hello support'), matching: find.byType(Align)).first,
    );
    expect(bubbleAlign.alignment, AlignmentDirectional.centerEnd);
  });
}

class _SupportApiClient implements ApiClient {
  final List<_PostRequest> postRequests = <_PostRequest>[];
  final List<String> getRequests = <String>[];
  Completer<ApiResult<http.Response>>? chatThreadCompleter;
  Completer<ApiResult<http.Response>>? sendMessageCompleter;
  List<Map<String, dynamic>> threadList = const <Map<String, dynamic>>[];
  List<Map<String, dynamic>> threadMessages = const <Map<String, dynamic>>[];
  Map<String, List<Map<String, dynamic>>> threadMessagesByThreadId =
      const <String, List<Map<String, dynamic>>>{};

  @override
  String? token;

  @override
  Future<void> cancelRequest() async {}

  @override
  Future<ApiResult<http.Response>> delete(String url, {Map<String, String>? headers}) async =>
      const Failure<http.Response>('offline');

  @override
  Future<ApiResult<http.Response>> get(
    String uri, {
    Map<String, String>? headers,
    Map<String, String>? queryParams,
  }) async {
    getRequests.add(uri);
    if (uri == Endpoints.chats) {
      return http.Response(jsonEncode(<String, dynamic>{'success': true, 'data': threadList}), 200).success;
    }
    if (uri.startsWith('${Endpoints.chatThreads}/') && uri.endsWith('/messages')) {
      final String threadId = uri.replaceFirst('${Endpoints.chatThreads}/', '').replaceFirst('/messages', '');
      return http.Response(
        jsonEncode(<String, dynamic>{
          'success': true,
          'data': threadMessagesByThreadId[threadId] ?? threadMessages,
        }),
        200,
      ).success;
    }
    if (uri == '${Endpoints.chatThreads}/support_thread_1/messages') {
      return http.Response(
        jsonEncode(<String, dynamic>{'success': true, 'data': threadMessages}),
        200,
      ).success;
    }
    return http.Response(jsonEncode(<String, dynamic>{'success': true, 'data': <dynamic>[]}), 200).success;
  }

  @override
  Future<ApiResult<http.Response>> patch(
    String url,
    Map<String, dynamic> body, {
    Map<String, String>? headers,
  }) async => const Failure<http.Response>('offline');

  @override
  Future<ApiResult<http.Response>> post(
    String url,
    Map<String, dynamic> body, {
    Map<String, String>? headers,
  }) async {
    postRequests.add(_PostRequest(url, body));
    if (url == Endpoints.chatThreads) {
      return chatThreadCompleter == null ? chatThreadResponse() : await chatThreadCompleter!.future;
    }
    if (url == '${Endpoints.chatThreads}/support_thread_1/messages') {
      return sendMessageCompleter == null
          ? messageResponse(body: body['body']?.toString() ?? '')
          : await sendMessageCompleter!.future;
    }
    return const Failure<http.Response>('offline');
  }

  @override
  Future<ApiResult<http.Response>> put(
    String url,
    Map<String, dynamic> body, {
    Map<String, String>? headers,
  }) async => const Failure<http.Response>('offline');

  @override
  void updateHeader(String token, String languageCode) {}

  ApiResult<http.Response> chatThreadResponse() {
    return http.Response(
      jsonEncode(<String, dynamic>{
        'success': true,
        'data': <String, dynamic>{
          'id': 'support_thread_1',
          'threadId': 'support_thread_1',
          'threadType': 'SUPPORT_CHAT',
          'sourceType': 'SUPPORT',
          'subject': 'Support Chat',
          'status': 'ACTIVE',
          'messages': <dynamic>[],
        },
      }),
      200,
    ).success;
  }

  ApiResult<http.Response> messageResponse({required String body, String senderRole = 'PROVIDER'}) {
    return http.Response(
      jsonEncode(<String, dynamic>{
        'success': true,
        'data': <String, dynamic>{
          'id': 'message_1',
          'body': body,
          'messageType': 'TEXT',
          'senderRole': senderRole,
          'createdAt': '2026-07-03T06:05:00.000Z',
        },
      }),
      200,
    ).success;
  }

  Map<String, dynamic> threadListItem({
    required String id,
    required String lastBody,
    required String lastMessageAt,
  }) {
    return <String, dynamic>{
      'id': id,
      'threadType': 'SUPPORT_CHAT',
      'sourceType': 'SUPPORT',
      'subject': 'Provider support',
      'status': 'ACTIVE',
      'updatedAt': lastMessageAt,
      'lastMessageAt': lastMessageAt,
      'lastMessage': <String, dynamic>{
        'id': '${id}_last_message',
        'bodyPreview': lastBody,
        'createdAt': lastMessageAt,
      },
    };
  }
}

extension _ResponseResult on http.Response {
  ApiResult<http.Response> get success => Success<http.Response>(this);
}

class _PostRequest {
  final String url;
  final Map<String, dynamic> body;

  const _PostRequest(this.url, this.body);
}

class _RecordingUrlLauncher extends UrlLauncherPlatform {
  final List<String> launchedUrls = <String>[];

  @override
  final LinkDelegate? linkDelegate = null;

  @override
  Future<bool> launchUrl(String url, LaunchOptions options) async {
    launchedUrls.add(url);
    return true;
  }
}

class _NoopProfileService implements ProfileService {
  const _NoopProfileService();

  @override
  Future<ProfileModel> getProfile() async => ProfileModel.empty();

  @override
  Future<ProfileModel?> updateProfile({required ProfileRequestModel request}) async => ProfileModel.empty();
}

class _NoopAuthService implements AuthService {
  @override
  SessionModel? get currentSession => null;

  @override
  bool get rememberMe => false;

  @override
  String get rememberedEmail => '';

  @override
  String get rememberedPassword => '';

  @override
  Future<bool> changePassword({required String currentPassword, required String newPassword}) async => true;

  @override
  Future<void> clearSession() async {}

  @override
  Future<bool> deleteAccount() async => true;

  @override
  Future<bool> deleteSession(String id) async => true;

  @override
  Future<bool> forgotPassword({required String email}) async => true;

  @override
  Future<List<SessionActivityModel>> getSessions() async => const <SessionActivityModel>[];

  @override
  Future<SessionModel?> guestSession({List<String> capabilities = const <String>[]}) async => null;

  @override
  Future<LoginResultModel> login({required String email, required String password}) async {
    return const LoginResultModel();
  }

  @override
  Future<bool> logout() async => true;

  @override
  Future<bool> logoutAllSessions() async => true;

  @override
  Future<SessionModel?> refreshSession() async => null;

  @override
  Future<SessionModel?> register(RegisterRequestModel request) async => null;

  @override
  Future<bool> resendOtp({required String email}) async => true;

  @override
  Future<bool> resendVerificationEmail({required String email}) async => true;

  @override
  Future<bool> resetPassword(ResetPasswordRequestModel request) async => true;

  @override
  Future<void> persistRememberedCredentials({required String email, required String password}) async {}

  @override
  Future<void> setRememberMe(bool value) async {}

  @override
  Future<UserModel?> me() async => null;

  @override
  Future<bool> verifyEmail({required String email, required String otp}) async => true;

  @override
  Future<bool> verifyResetOtp({required String email, required String otp}) async => true;
}
