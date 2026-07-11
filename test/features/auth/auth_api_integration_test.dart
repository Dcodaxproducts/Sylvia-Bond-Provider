import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart' hide Response;
import 'package:http/http.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sylvia_bond_provider/core/api/api_client.dart';
import 'package:sylvia_bond_provider/core/api/api_result.dart';
import 'package:sylvia_bond_provider/features/auth/data/model/models.dart';
import 'package:sylvia_bond_provider/features/auth/data/repository/auth_repo.dart';
import 'package:sylvia_bond_provider/features/auth/data/repository/session_repo.dart';
import 'package:sylvia_bond_provider/features/auth/domain/binding/auth_binding.dart';
import 'package:sylvia_bond_provider/features/auth/domain/service/auth_service.dart';
import 'package:sylvia_bond_provider/features/auth/domain/service/auth_service_impl.dart';

void main() {
  group('auth API integration contracts', () {
    test('provider register request serializes the current Swagger DTO', () {
      const RegisterRequestModel request = RegisterRequestModel(
        email: 'provider@example.com',
        password: 'Password123',
        firstName: 'Shafique',
        lastName: 'Khan',
        businessName: 'Global Logistics',
        businessCategoryId: 'category-1',
        businessAddress: '12 Main Street',
        location: LocationRequestModel(latitude: 31.5, longitude: 74.3),
      );

      final Map<String, dynamic> json = request.toJson();
      final Map<String, dynamic> location = json['location'] as Map<String, dynamic>;

      expect(json['firstName'], 'Shafique');
      expect(json['lastName'], 'Khan');
      expect(json.containsKey('name'), isFalse);
      expect(json.containsKey('autoAcceptOrders'), isFalse);
      expect(location, <String, dynamic>{'lat': 31.5, 'lng': 74.3});
      expect(location.containsKey('latitude'), isFalse);
      expect(location.containsKey('longitude'), isFalse);
    });

    test('login parses nested token envelope and persists the session', () async {
      final _RecordingAuthRepo authRepo = _RecordingAuthRepo(
        loginResult: Success<Response>(
          Response(
            jsonEncode(<String, dynamic>{
              'success': true,
              'data': <String, dynamic>{
                'tokens': <String, dynamic>{'accessToken': 'access-token', 'refreshToken': 'refresh-token'},
                'user': <String, dynamic>{
                  'id': 'user-1',
                  'email': 'provider@example.com',
                  'role': 'PROVIDER',
                },
              },
              'message': 'Logged in successfully',
            }),
            201,
          ),
        ),
      );
      final _RecordingSessionRepo sessionRepo = _RecordingSessionRepo();
      final AuthServiceImpl service = AuthServiceImpl(authRepo: authRepo, sessionRepo: sessionRepo);

      final LoginResultModel result = await service.login(
        email: 'provider@example.com',
        password: 'Password123',
      );

      expect(authRepo.loginBodies, <Map<String, dynamic>>[
        <String, dynamic>{'email': 'provider@example.com', 'password': 'Password123'},
      ]);
      expect(result.session?.accessToken, 'access-token');
      expect(result.session?.refreshToken, 'refresh-token');
      expect(result.session?.user?.email, 'provider@example.com');
      expect(sessionRepo.savedSession?.accessToken, 'access-token');
      expect(sessionRepo.savedSession?.refreshToken, 'refresh-token');
    });

    test('login rejects non-provider sessions before persistence', () async {
      final _RecordingAuthRepo authRepo = _RecordingAuthRepo(
        loginResult: Success<Response>(
          Response(
            jsonEncode(<String, dynamic>{
              'success': true,
              'data': <String, dynamic>{
                'tokens': <String, dynamic>{'accessToken': 'access-token', 'refreshToken': 'refresh-token'},
                'user': <String, dynamic>{
                  'id': 'user-1',
                  'email': 'customer@example.com',
                  'role': 'CUSTOMER',
                },
              },
            }),
            201,
          ),
        ),
      );
      final _RecordingSessionRepo sessionRepo = _RecordingSessionRepo();
      final AuthServiceImpl service = AuthServiceImpl(authRepo: authRepo, sessionRepo: sessionRepo);

      final LoginResultModel result = await service.login(
        email: 'customer@example.com',
        password: 'Password123',
      );

      expect(result.session, isNull);
      expect(sessionRepo.savedSession, isNull);
    });

    test('session management parses active sessions and sends revoke actions', () async {
      final _RecordingAuthRepo authRepo = _RecordingAuthRepo(
        loginResult: _RecordingAuthRepo.success(),
        sessionsResult: Success<Response>(
          Response(
            jsonEncode(<String, dynamic>{
              'success': true,
              'data': <Map<String, dynamic>>[
                <String, dynamic>{
                  'id': 'session-1',
                  'deviceName': 'iPhone 17',
                  'platform': 'IOS',
                  'ipAddress': '127.0.0.1',
                  'isCurrent': true,
                  'lastSeenAt': '2026-06-24T10:00:00.000Z',
                },
              ],
            }),
            200,
          ),
        ),
      );
      final AuthServiceImpl service = AuthServiceImpl(
        authRepo: authRepo,
        sessionRepo: _RecordingSessionRepo(),
      );

      final List<SessionActivityModel> sessions = await service.getSessions();
      final bool loggedOutAll = await service.logoutAllSessions();
      final bool deleted = await service.deleteSession('session-1');

      expect(sessions.single.id, 'session-1');
      expect(sessions.single.deviceName, 'iPhone 17');
      expect(sessions.single.isCurrent, isTrue);
      expect(loggedOutAll, isTrue);
      expect(deleted, isTrue);
      expect(authRepo.deletedSessionIds, <String>['session-1']);
      expect(authRepo.logoutAllCalled, isTrue);
    });

    test('account email verification uses public email otp endpoint after unverified login', () async {
      final _RecordingAuthRepo authRepo = _RecordingAuthRepo(loginResult: _RecordingAuthRepo.success());
      final AuthServiceImpl service = AuthServiceImpl(
        authRepo: authRepo,
        sessionRepo: _RecordingSessionRepo(),
      );

      final bool verified = await service.verifyEmail(email: 'provider@example.com', otp: '123456');

      expect(verified, isTrue);
      expect(authRepo.verifyResetOtpBodies, <Map<String, dynamic>>[
        <String, dynamic>{'email': 'provider@example.com', 'otp': '123456'},
      ]);
      expect(authRepo.verifyEmailBodies, isEmpty);
    });

    test('binding resolves auth service with category repo dependency', () async {
      Get.testMode = true;
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      addTearDown(() {
        Get.reset();
        Get.testMode = false;
      });

      Get.put<SharedPreferences>(prefs);
      Get.put<ApiClient>(_NoopApiClient());

      AuthBinding().dependencies();

      expect(() => Get.find<AuthService>(), returnsNormally);
    });
  });
}

class _RecordingAuthRepo implements AuthRepo {
  final ApiResult<Response> loginResult;
  final ApiResult<Response> sessionsResult;

  final List<Map<String, dynamic>> loginBodies = <Map<String, dynamic>>[];
  final List<Map<String, dynamic>> verifyEmailBodies = <Map<String, dynamic>>[];
  final List<Map<String, dynamic>> verifyResetOtpBodies = <Map<String, dynamic>>[];
  final List<String> deletedSessionIds = <String>[];
  bool logoutAllCalled = false;

  _RecordingAuthRepo({required this.loginResult, ApiResult<Response>? sessionsResult})
    : sessionsResult = sessionsResult ?? success();

  @override
  Future<ApiResult<Response>> login(Map<String, dynamic> body) async {
    loginBodies.add(body);
    return loginResult;
  }

  @override
  Future<ApiResult<Response>> cancelDeletion() async => success();

  @override
  Future<ApiResult<Response>> changePassword(Map<String, dynamic> body) async => success();

  @override
  Future<ApiResult<Response>> deleteAccount() async => success();

  @override
  Future<ApiResult<Response>> deleteSession(String id) async {
    deletedSessionIds.add(id);
    return success();
  }

  @override
  Future<ApiResult<Response>> forgotPassword(Map<String, dynamic> body) async => success();

  @override
  Future<ApiResult<Response>> guestSession(Map<String, dynamic> body) async => success();

  @override
  Future<ApiResult<Response>> logout() async => success();

  @override
  Future<ApiResult<Response>> logoutAllSessions() async {
    logoutAllCalled = true;
    return success();
  }

  @override
  Future<ApiResult<Response>> me() async => success();

  @override
  Future<ApiResult<Response>> refresh(Map<String, dynamic> body) async => success();

  @override
  Future<ApiResult<Response>> register(Map<String, dynamic> body) async => success();

  @override
  Future<ApiResult<Response>> resendOtp(Map<String, dynamic> body) async => success();

  @override
  Future<ApiResult<Response>> resendVerificationEmail(Map<String, dynamic> body) async => success();

  @override
  Future<ApiResult<Response>> resetPassword(Map<String, dynamic> body) async => success();

  @override
  Future<ApiResult<Response>> sessions() async => sessionsResult;

  @override
  Future<ApiResult<Response>> updateMe(Map<String, dynamic> body) async => success();

  @override
  Future<ApiResult<Response>> verifyEmail(Map<String, dynamic> body) async {
    verifyEmailBodies.add(body);
    return success();
  }

  @override
  Future<ApiResult<Response>> verifyResetOtp(Map<String, dynamic> body) async {
    verifyResetOtpBodies.add(body);
    return success();
  }

  static ApiResult<Response> success() => Success<Response>(Response('{"success":true,"data":null}', 200));
}

class _RecordingSessionRepo implements SessionRepo {
  SessionModel? savedSession;

  @override
  String? get refreshToken => null;

  @override
  bool get rememberMe => false;

  @override
  String get rememberedEmail => '';

  @override
  String get rememberedPassword => '';

  @override
  Future<void> clearSession() async => savedSession = null;

  @override
  Future<void> saveRememberedCredentials({required String email, required String password}) async {}

  @override
  Future<void> saveSession(SessionModel session) async => savedSession = session;

  @override
  Future<void> setRememberMe(bool value) async {}
}

class _NoopApiClient implements ApiClient {
  @override
  String? token;

  @override
  Future<void> cancelRequest() async {}

  @override
  Future<ApiResult<Response>> delete(String url, {Map<String, String>? headers}) async =>
      Success<Response>(Response('{"success":true}', 200));

  @override
  Future<ApiResult<Response>> get(
    String uri, {
    Map<String, String>? headers,
    Map<String, String>? queryParams,
  }) async => Success<Response>(Response('{"success":true,"data":[]}', 200));

  @override
  Future<ApiResult<Response>> patch(
    String url,
    Map<String, dynamic> body, {
    Map<String, String>? headers,
  }) async => Success<Response>(Response('{"success":true}', 200));

  @override
  Future<ApiResult<Response>> post(
    String url,
    Map<String, dynamic> body, {
    Map<String, String>? headers,
  }) async => Success<Response>(Response('{"success":true}', 200));

  @override
  Future<ApiResult<Response>> put(
    String url,
    Map<String, dynamic> body, {
    Map<String, String>? headers,
  }) async => Success<Response>(Response('{"success":true}', 200));

  @override
  void updateHeader(String token, String languageCode) {}
}
