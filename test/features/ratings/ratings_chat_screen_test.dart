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
import 'package:sylvia_bond_provider/core/design/app_radius.dart';
import 'package:sylvia_bond_provider/core/utils/endpoints.dart';
import 'package:sylvia_bond_provider/core/widgets/primary_button.dart';
import 'package:sylvia_bond_provider/core/widgets/textfield.dart';
import 'package:sylvia_bond_provider/features/auth/data/model/models.dart';
import 'package:sylvia_bond_provider/features/auth/domain/service/auth_service.dart';
import 'package:sylvia_bond_provider/features/auth/presentation/controller/auth_controller.dart';
import 'package:sylvia_bond_provider/features/chat/domain/binding/chat_binding.dart';
import 'package:sylvia_bond_provider/features/chat/presentation/controller/chat_controller.dart';
import 'package:sylvia_bond_provider/features/chat/presentation/view/customer_chat_screen.dart';
import 'package:sylvia_bond_provider/features/profile/data/model/models.dart';
import 'package:sylvia_bond_provider/features/profile/domain/service/profile_service.dart';
import 'package:sylvia_bond_provider/features/profile/presentation/controller/profile_controller.dart';
import 'package:sylvia_bond_provider/features/ratings/data/enum/review_status.dart';
import 'package:sylvia_bond_provider/features/ratings/data/model/models.dart';
import 'package:sylvia_bond_provider/features/ratings/domain/binding/ratings_binding.dart';
import 'package:sylvia_bond_provider/features/ratings/presentation/controller/ratings_controller.dart';
import 'package:sylvia_bond_provider/features/ratings/presentation/view/customer_reviews_screen.dart';
import 'package:sylvia_bond_provider/features/ratings/presentation/view/respond_to_review_screen.dart';
import 'package:sylvia_bond_provider/features/settings/domain/binding/settings_binding.dart';
import 'package:sylvia_bond_provider/features/settings/presentation/view/settings_screen.dart';

void main() {
  final TestWidgetsFlutterBinding binding = TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    binding.window.physicalSizeTestValue = const Size(375, 812);
    binding.window.devicePixelRatioTestValue = 1.0;
    Get.reset();
    Get.testMode = true;
    Get.lazyPut<AuthController>(() => AuthController(authService: _NoopAuthService()));
    Get.lazyPut<ProfileController>(() => ProfileController(profileService: const _NoopProfileService()));
    Get.lazyPut<ApiClient>(() => _RatingsTestApiClient());
    RatingsBinding().dependencies();
    ChatBinding().dependencies();
  });

  tearDown(() {
    binding.window.clearPhysicalSizeTestValue();
    binding.window.clearDevicePixelRatioTestValue();
    Get.testMode = false;
    Get.reset();
  });

  test('ratings feature keeps the full architecture layer scaffold', () {
    final List<String> expectedFiles = <String>[
      'lib/features/ratings/data/enum/review_status.dart',
      'lib/features/ratings/data/model/models.dart',
      'lib/features/ratings/data/repository/ratings_repo.dart',
      'lib/features/ratings/data/repository/ratings_repo_impl.dart',
      'lib/features/ratings/domain/service/ratings_service.dart',
      'lib/features/ratings/domain/service/ratings_service_impl.dart',
      'lib/features/ratings/domain/binding/ratings_binding.dart',
      'lib/features/ratings/presentation/controller/ratings_controller.dart',
      'lib/features/ratings/presentation/view/customer_reviews_screen.dart',
      'lib/features/ratings/presentation/view/respond_to_review_screen.dart',
      'lib/features/chat/data/model/models.dart',
      'lib/features/chat/data/repository/chat_repo.dart',
      'lib/features/chat/data/repository/chat_repo_impl.dart',
      'lib/features/chat/domain/service/chat_service.dart',
      'lib/features/chat/domain/service/chat_service_impl.dart',
      'lib/features/chat/domain/binding/chat_binding.dart',
      'lib/features/chat/presentation/controller/chat_controller.dart',
      'lib/features/chat/presentation/view/chat_threads_screen.dart',
      'lib/features/chat/presentation/view/customer_chat_screen.dart',
    ];

    for (final String path in expectedFiles) {
      expect(File(path).existsSync(), isTrue, reason: '$path should exist');
    }

    final String bindingSource = File(
      'lib/features/ratings/domain/binding/ratings_binding.dart',
    ).readAsStringSync();
    final String controllerSource = File(
      'lib/features/ratings/presentation/controller/ratings_controller.dart',
    ).readAsStringSync();
    final String settingsSource = File(
      'lib/features/settings/presentation/view/settings_screen.dart',
    ).readAsStringSync();

    expect(bindingSource, contains('Get.lazyPut<RatingsRepo>'));
    expect(bindingSource, contains('Get.lazyPut<RatingsService>'));
    expect(bindingSource, contains('RatingsController(ratingsService: Get.find())'));
    expect(controllerSource, contains('final RatingsService ratingsService'));
    expect(controllerSource, isNot(contains('TextEditingController')));
    expect(controllerSource, isNot(contains('GlobalKey<FormState>')));
    expect(settingsSource, isNot(contains("case 'ratings_chat':")));
    expect(settingsSource, contains("case 'ratings':"));
    expect(settingsSource, contains('AppNav.push(const CustomerReviewsScreen())'));
    expect(settingsSource, contains("case 'chat':"));
    expect(settingsSource, contains('AppNav.push(const ChatThreadsScreen())'));
  });

  test('ratings controller exposes summary, filters reviews, and stores local reply state', () async {
    final RatingsController controller = RatingsController.find;
    await controller.loadRatings();
    await ChatController.find.loadThreads();

    expect(controller.data.averageRating, '4.8');
    expect(controller.data.reviewCountLabelKey, 'based_on_128_reviews');
    expect(controller.data.reviews.length, 3);
    expect(ChatController.find.threads.first.customerNameKey, 'john_doe');
    expect(controller.selectedFilter, ReviewStatus.all);
    expect(controller.visibleReviews.length, controller.data.reviews.length);

    controller.selectFilter(ReviewStatus.newReview);
    expect(controller.visibleReviews.map((ReviewModel review) => review.customerNameKey), <String>['alex_r']);

    await controller.saveReply('review_alex', 'Thank you, Alex.');
    expect(controller.replyFor('review_alex'), 'Thank you, Alex.');
  });

  testWidgets('customer reviews screen matches Ratings entry structure and opens routes', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (BuildContext context, Widget? child) {
          return GetMaterialApp(initialBinding: RatingsBinding(), home: const CustomerReviewsScreen());
        },
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byKey(const ValueKey<String>('customer_reviews_screen')), findsOneWidget);
    expect(find.text('customer_reviews'), findsOneWidget);
    expect(find.text('4.8'), findsOneWidget);
    expect(find.text('based_on_128_reviews'), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('dashboard_bottom_nav')), findsNothing);
    expect(find.byType(ChoiceChip), findsNothing);
    expect(find.text('all_reviews'), findsNothing);
    expect(find.text('new_reviews'), findsNothing);
    expect(find.text('replied'), findsNothing);
    final Container summaryCard = tester.widget<Container>(
      find.byKey(const ValueKey<String>('ratings_summary_card')),
    );
    final BoxDecoration summaryDecoration = summaryCard.decoration! as BoxDecoration;
    expect(summaryDecoration.borderRadius, AppRadius.r16);

    final Finder reviewsScroll = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(find.text('latest_reviews'), 220, scrollable: reviewsScroll);
    expect(find.text('latest_reviews'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('alex_r'), 220, scrollable: reviewsScroll);
    expect(find.text('alex_r'), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('inline_reply_composer_review_alex')), findsNothing);
    expect(find.byKey(const ValueKey<String>('review_reply_review_alex')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey<String>('reviews_filter_button')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey<String>('review_filter_sheet')), findsOneWidget);
    expect(find.text('Needs Reply'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey<String>('review_filter_WITHOUT_RESPONSE')));
    await tester.pumpAndSettle();
    expect(RatingsController.find.selectedFilter, ReviewStatus.newReview);

    await tester.ensureVisible(find.byKey(const ValueKey<String>('review_chat_review_alex')));
    await tester.tap(find.byKey(const ValueKey<String>('review_chat_review_alex')));
    await tester.pumpAndSettle();
    expect(find.byType(CustomerChatScreen), findsOneWidget);

    await tester.tap(find.byIcon(Iconsax.arrow_left_2).first);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey<String>('review_reply_review_alex')),
      120,
      scrollable: reviewsScroll,
    );
    await tester.ensureVisible(find.byKey(const ValueKey<String>('review_reply_review_alex')));
    await tester.tap(find.byKey(const ValueKey<String>('review_reply_review_alex')));
    await tester.pumpAndSettle();
    expect(find.byType(RespondToReviewScreen), findsOneWidget);
  });

  testWidgets('respond to review screen uses a real response form', (WidgetTester tester) async {
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (BuildContext context, Widget? child) {
          return GetMaterialApp(
            initialBinding: RatingsBinding(),
            home: const RespondToReviewScreen(reviewId: 'review_sarah'),
          );
        },
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byKey(const ValueKey<String>('respond_to_review_screen')), findsOneWidget);
    expect(find.text('respond_to_review'), findsOneWidget);
    expect(find.text('customer_review'), findsOneWidget);
    expect(find.text('sarah_jenkins'), findsOneWidget);
    expect(find.byType(CustomTextField), findsOneWidget);
    expect(find.byType(PrimaryButton), findsOneWidget);
    expect(find.text('send_reply'), findsOneWidget);
    expect(find.text('load_more_reviews'), findsNothing);

    await tester.enterText(find.byType(TextFormField), 'Thank you for your kind review.');
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -520));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byType(PrimaryButton));
    await tester.tap(find.byType(PrimaryButton));
    await tester.pumpAndSettle();
    expect(RatingsController.find.replyFor('review_sarah'), 'Thank you for your kind review.');
  });

  testWidgets('customer chat screen renders messages and sends local text', (WidgetTester tester) async {
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (BuildContext context, Widget? child) {
          return GetMaterialApp(
            initialBinding: RatingsBinding(),
            home: const CustomerChatScreen(threadId: 'chat_john'),
          );
        },
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byKey(const ValueKey<String>('customer_chat_screen')), findsOneWidget);
    expect(find.text('john_doe'), findsOneWidget);
    expect(find.text('order_88421'), findsOneWidget);
    expect(find.text('customer_status_message'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('provider_quality_reply'),
      220,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('provider_quality_reply'), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('chat_photo_message')), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('chat_image_message_placeholder')), findsOneWidget);
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey<String>('chat_voice_message')),
      220,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.byKey(const ValueKey<String>('chat_voice_message')), findsOneWidget);
    expect(find.byType(TextFormField), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('chat_add_attachment_button')), findsNothing);
    expect(find.byKey(const ValueKey<String>('chat_gallery_button')), findsNothing);
    expect(find.byKey(const ValueKey<String>('chat_microphone_button')), findsNothing);
    expect(find.byKey(const ValueKey<String>('quick_reply_tracking_info')), findsOneWidget);

    await tester.enterText(find.byType(TextFormField), 'Tracking is on the way.');
    await tester.tap(find.byKey(const ValueKey<String>('chat_send_button')));
    await tester.pumpAndSettle();
    expect(find.text('Tracking is on the way.'), findsOneWidget);
  });

  testWidgets('settings ratings and chat rows open separate routes', (WidgetTester tester) async {
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (BuildContext context, Widget? child) {
          return GetMaterialApp(
            initialBinding: BindingsBuilder(() {
              if (Get.isRegistered<ApiClient>()) {
                Get.delete<ApiClient>(force: true);
              }
              Get.put<ApiClient>(_RatingsTestApiClient(), permanent: true);
              if (!Get.isRegistered<ProfileController>()) {
                Get.lazyPut<ProfileController>(
                  () => ProfileController(profileService: const _NoopProfileService()),
                );
              }
              SettingsBinding().dependencies();
              RatingsBinding().dependencies();
              ChatBinding().dependencies();
            }),
            home: const SettingsScreen(),
          );
        },
      ),
    );
    await tester.pumpAndSettle();

    final Finder settingsScroll = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey<String>('settings_item_ratings')),
      320,
      scrollable: settingsScroll,
    );
    await tester.ensureVisible(find.byKey(const ValueKey<String>('settings_item_ratings')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey<String>('settings_item_ratings')));
    await tester.pumpAndSettle();

    expect(find.byType(CustomerReviewsScreen), findsOneWidget);
    expect(find.text('customer_reviews'), findsOneWidget);

    await tester.tap(find.byIcon(Iconsax.arrow_left_2).first);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey<String>('settings_item_chat')),
      320,
      scrollable: settingsScroll,
    );
    await tester.ensureVisible(find.byKey(const ValueKey<String>('settings_item_chat')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey<String>('settings_item_chat')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey<String>('chat_threads_screen')), findsOneWidget);
    expect(find.text('customer_chat'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

class _RatingsTestApiClient implements ApiClient {
  @override
  String? token;

  @override
  Future<void> cancelRequest() async {}

  @override
  Future<ApiResult<http.Response>> delete(String url, {Map<String, String>? headers}) async =>
      Success<http.Response>(http.Response('{"success":true,"data":{"deleted":true}}', 200));

  @override
  Future<ApiResult<http.Response>> get(
    String uri, {
    Map<String, String>? headers,
    Map<String, String>? queryParams,
  }) async {
    if (uri == Endpoints.providerReviewsSummary) {
      return Success<http.Response>(http.Response(_ratingsSummaryEnvelope(), 200));
    }
    if (uri == Endpoints.providerReviewsFilterOptions) {
      return Success<http.Response>(http.Response(_reviewFiltersEnvelope(), 200));
    }
    if (uri == Endpoints.providerReviews) {
      return Success<http.Response>(http.Response(_reviewsEnvelope(queryParams), 200));
    }
    if (uri.startsWith('${Endpoints.providerReviews}/')) {
      final String reviewId = uri.split('/').last;
      return Success<http.Response>(http.Response(_reviewEnvelope(id: reviewId), 200));
    }
    if (uri == Endpoints.chats) {
      return Success<http.Response>(http.Response(_chatThreadsEnvelope(), 200));
    }
    if (uri == '${Endpoints.chatThreads}/chat_john') {
      return Success<http.Response>(http.Response(_chatThreadEnvelope(), 200));
    }
    if (uri == '${Endpoints.chatThreads}/chat_john/messages') {
      return Success<http.Response>(http.Response(_chatMessagesEnvelope(), 200));
    }
    if (uri == Endpoints.chatQuickReplies) {
      return Success<http.Response>(
        http.Response(
          jsonEncode(<String, dynamic>{
            'success': true,
            'data': <String>['tracking_info'],
          }),
          200,
        ),
      );
    }
    return const Failure<http.Response>('offline');
  }

  @override
  Future<ApiResult<http.Response>> patch(
    String url,
    Map<String, dynamic> body, {
    Map<String, String>? headers,
  }) async => _responseSuccess(body);

  @override
  Future<ApiResult<http.Response>> post(
    String url,
    Map<String, dynamic> body, {
    Map<String, String>? headers,
  }) async {
    if (url.contains('/messages')) {
      return Success<http.Response>(
        http.Response(
          jsonEncode(<String, dynamic>{
            'success': true,
            'data': <String, dynamic>{
              'id': 'chat-message-1',
              'messageType': body['messageType'],
              'body': body['body'],
              'senderRole': 'PROVIDER',
              'createdAt': '2026-07-01T09:00:00.000Z',
            },
          }),
          200,
        ),
      );
    }
    return _responseSuccess(body);
  }

  @override
  Future<ApiResult<http.Response>> put(
    String url,
    Map<String, dynamic> body, {
    Map<String, String>? headers,
  }) async => const Failure<http.Response>('offline');

  @override
  void updateHeader(String token, String languageCode) {}

  ApiResult<http.Response> _responseSuccess(Map<String, dynamic> body) {
    final String responseBody = body['body']?.toString() ?? '';
    return Success<http.Response>(
      http.Response(
        jsonEncode(<String, dynamic>{
          'success': true,
          'data': <String, dynamic>{
            'id': 'review_sarah',
            'rating': 5,
            'comment': 'sarah_review_body',
            'createdAt': '2026-06-24T09:30:00.000Z',
            'likes': 8,
            'order': <String, dynamic>{'orderNumber': 'order_88421'},
            'customer': <String, dynamic>{'name': 'sarah_jenkins'},
            'response': <String, dynamic>{'body': responseBody},
          },
        }),
        200,
      ),
    );
  }
}

String _ratingsSummaryEnvelope() {
  return jsonEncode(<String, dynamic>{
    'success': true,
    'data': <String, dynamic>{
      'averageRating': 4.8,
      'reviewCount': 128,
      'distribution': <String, dynamic>{'5': 102, '4': 18, '3': 5, '2': 2, '1': 1},
    },
  });
}

String _reviewFiltersEnvelope() {
  return jsonEncode(<String, dynamic>{
    'success': true,
    'data': <String, dynamic>{
      'responseFilters': <Map<String, dynamic>>[
        <String, dynamic>{'key': 'ALL', 'label': 'All'},
        <String, dynamic>{'key': 'WITHOUT_RESPONSE', 'label': 'Needs Reply'},
        <String, dynamic>{'key': 'WITH_RESPONSE', 'label': 'Replied'},
      ],
    },
  });
}

String _reviewsEnvelope(Map<String, String>? queryParams) {
  final String? status = queryParams?['hasResponse'];
  final List<Map<String, dynamic>> reviews = <Map<String, dynamic>>[
    _reviewJson(id: 'review_alex', customerName: 'alex_r', responseBody: null, chatThreadId: 'chat_john'),
    _reviewJson(
      id: 'review_sarah',
      customerName: 'sarah_jenkins',
      responseBody: 'sarah_existing_response',
      chatThreadId: 'chat_john',
    ),
    _reviewJson(
      id: 'review_mike',
      customerName: 'mike_t',
      responseBody: 'mike_existing_response',
      chatThreadId: 'chat_john',
    ),
  ];
  final List<Map<String, dynamic>> filtered = switch (status) {
    'false' => reviews.where((Map<String, dynamic> review) => review['response'] == null).toList(),
    'true' => reviews.where((Map<String, dynamic> review) => review['response'] != null).toList(),
    _ => reviews,
  };

  return jsonEncode(<String, dynamic>{
    'success': true,
    'data': <String, dynamic>{'items': filtered},
    'meta': <String, dynamic>{'page': 1, 'totalPages': 1},
  });
}

String _reviewEnvelope({required String id}) {
  final String customerName = id == 'review_sarah' ? 'sarah_jenkins' : 'alex_r';
  return jsonEncode(<String, dynamic>{
    'success': true,
    'data': _reviewJson(
      id: id,
      customerName: customerName,
      responseBody: id == 'review_alex' ? null : 'sarah_existing_response',
      chatThreadId: 'chat_john',
    ),
  });
}

Map<String, dynamic> _reviewJson({
  required String id,
  required String customerName,
  required String? responseBody,
  required String chatThreadId,
}) {
  return <String, dynamic>{
    'id': id,
    'rating': 5,
    'comment': id == 'review_alex' ? 'alex_review_body' : 'sarah_review_body',
    'createdAt': '2026-06-24T09:30:00.000Z',
    'likes': 8,
    'chatThreadId': chatThreadId,
    'order': <String, dynamic>{'orderNumber': 'order_88421'},
    'customer': <String, dynamic>{'name': customerName},
    if (responseBody != null) 'response': <String, dynamic>{'body': responseBody},
  };
}

String _chatThreadsEnvelope() {
  return jsonEncode(<String, dynamic>{
    'success': true,
    'data': <String, dynamic>{
      'items': <Map<String, dynamic>>[_chatThreadJson()],
    },
  });
}

String _chatThreadEnvelope() {
  return jsonEncode(<String, dynamic>{'success': true, 'data': _chatThreadJson()});
}

Map<String, dynamic> _chatThreadJson() {
  return <String, dynamic>{
    'id': 'chat_john',
    'status': 'ACTIVE',
    'sourceId': 'order_88421',
    'customer': <String, dynamic>{'name': 'john_doe'},
    'quickReplies': <String>['tracking_info'],
    'messages': _chatMessagesJson(),
  };
}

String _chatMessagesEnvelope() {
  return jsonEncode(<String, dynamic>{
    'success': true,
    'data': <String, dynamic>{'items': _chatMessagesJson()},
  });
}

List<Map<String, dynamic>> _chatMessagesJson() {
  return <Map<String, dynamic>>[
    <String, dynamic>{
      'id': 'message-1',
      'messageType': 'TEXT',
      'body': 'customer_status_message',
      'senderRole': 'CUSTOMER',
      'createdAt': '2026-07-01T08:45:00.000Z',
    },
    <String, dynamic>{
      'id': 'message-2',
      'messageType': 'TEXT',
      'body': 'provider_quality_reply',
      'senderRole': 'PROVIDER',
      'createdAt': '2026-07-01T08:48:00.000Z',
    },
    <String, dynamic>{
      'id': 'message-3',
      'messageType': 'IMAGE',
      'body': 'package_ready',
      'senderRole': 'PROVIDER',
      'createdAt': '2026-07-01T08:50:00.000Z',
    },
    <String, dynamic>{
      'id': 'message-4',
      'messageType': 'AUDIO',
      'body': 'voice_note',
      'senderRole': 'PROVIDER',
      'createdAt': '2026-07-01T08:52:00.000Z',
    },
  ];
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
  Future<bool> changePassword({required String currentPassword, required String newPassword}) async => false;

  @override
  Future<bool> deleteAccount() async => false;

  @override
  Future<void> clearSession() async {}

  @override
  Future<bool> deleteSession(String id) async => false;

  @override
  Future<bool> forgotPassword({required String email}) async => false;

  @override
  Future<List<SessionActivityModel>> getSessions() async => const <SessionActivityModel>[];

  @override
  Future<SessionModel?> guestSession({List<String> capabilities = const <String>[]}) async => null;

  @override
  Future<LoginResultModel> login({required String email, required String password}) async =>
      const LoginResultModel();

  @override
  Future<bool> logout() async => false;

  @override
  Future<bool> logoutAllSessions() async => false;

  @override
  Future<UserModel?> me() async => null;

  @override
  Future<void> persistRememberedCredentials({required String email, required String password}) async {}

  @override
  Future<SessionModel?> refreshSession() async => null;

  @override
  Future<SessionModel?> register(RegisterRequestModel request) async => null;

  @override
  Future<bool> resendOtp({required String email}) async => false;

  @override
  Future<bool> resendVerificationEmail({required String email}) async => false;

  @override
  Future<bool> resetPassword(ResetPasswordRequestModel request) async => false;

  @override
  Future<void> setRememberMe(bool value) async {}

  @override
  Future<bool> verifyEmail({required String email, required String otp}) async => false;

  @override
  Future<bool> verifyResetOtp({required String email, required String otp}) async => false;
}
