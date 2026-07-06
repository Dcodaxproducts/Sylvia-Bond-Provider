import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sylvia_bond_provider/core/api/api_client_impl.dart';
import 'package:sylvia_bond_provider/core/api/api_result.dart';
import 'package:sylvia_bond_provider/core/utils/app_constants.dart';
import 'package:sylvia_bond_provider/core/utils/endpoints.dart';
import 'package:sylvia_bond_provider/core/utils/shared_keys.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('invalid bearer token response invokes unauthorized handler once', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final _StaticClient staticClient = _StaticClient(
      http.Response(
        jsonEncode(<String, dynamic>{
          'success': false,
          'data': null,
          'message': 'Invalid bearer token',
          'error': <String, dynamic>{'code': 'UnauthorizedException', 'message': 'Invalid bearer token'},
          'meta': <String, dynamic>{'statusCode': 401},
        }),
        401,
      ),
    );
    int unauthorizedCount = 0;
    final ApiClientImpl client =
        ApiClientImpl(
          prefs: prefs,
          baseUrl: AppConstants.baseUrl,
          clientFactory: () => staticClient,
          connectivityChecker: () async => true,
          errorReporter: (String message) {},
        )..setUnauthorizedHandler(() async {
          unauthorizedCount++;
        });

    final ApiResult<http.Response> result = await client.get('api/v1/provider/dashboard');
    await Future<void>.delayed(Duration.zero);

    expect(result, isA<Failure<http.Response>>());
    expect(unauthorizedCount, 1);

    await client.get('api/v1/provider/dashboard');
    await Future<void>.delayed(Duration.zero);
    expect(unauthorizedCount, 1);
  });

  test('public auth requests omit stale bearer token headers', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{SharedKeys.token: 'stale-token'});
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final _RecordingClient recordingClient = _RecordingClient(http.Response('{"success":true}', 200));
    final ApiClientImpl client = ApiClientImpl(
      prefs: prefs,
      baseUrl: AppConstants.baseUrl,
      clientFactory: () => recordingClient,
      connectivityChecker: () async => true,
      errorReporter: (String message) {},
    );

    await client.post(Endpoints.authVerifyResetOtp, <String, dynamic>{
      'email': 'provider@example.com',
      'otp': '123456',
    });

    expect(recordingClient.requests.single.headers.containsKey('Authorization'), isFalse);
  });

  test('protected requests include bearer token headers', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{SharedKeys.token: 'valid-token'});
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final _RecordingClient recordingClient = _RecordingClient(http.Response('{"success":true}', 200));
    final ApiClientImpl client = ApiClientImpl(
      prefs: prefs,
      baseUrl: AppConstants.baseUrl,
      clientFactory: () => recordingClient,
      connectivityChecker: () async => true,
      errorReporter: (String message) {},
    );

    await client.get(Endpoints.providerDashboard);

    expect(recordingClient.requests.single.headers['Authorization'], 'Bearer valid-token');
  });
}

class _StaticClient extends http.BaseClient {
  final http.Response response;

  _StaticClient(this.response);

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    return http.StreamedResponse(
      Stream<List<int>>.value(response.bodyBytes),
      response.statusCode,
      request: request,
      headers: response.headers,
      reasonPhrase: response.reasonPhrase,
    );
  }
}

class _RecordingClient extends http.BaseClient {
  final http.Response response;
  final List<http.BaseRequest> requests = <http.BaseRequest>[];

  _RecordingClient(this.response);

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    requests.add(request);
    return http.StreamedResponse(
      Stream<List<int>>.value(response.bodyBytes),
      response.statusCode,
      request: request,
      headers: response.headers,
      reasonPhrase: response.reasonPhrase,
    );
  }
}
