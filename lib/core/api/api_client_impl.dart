import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:sylvia_bond_provider/core/api/api_client.dart';
import 'package:sylvia_bond_provider/core/api/api_result.dart';
import 'package:sylvia_bond_provider/core/api/error.dart';
import 'package:sylvia_bond_provider/core/helper/connectivity.dart';
import 'package:sylvia_bond_provider/features/language/data/model/language.dart';
import 'package:sylvia_bond_provider/imports.dart';

class ApiClientImpl extends GetxService implements ApiClient {
  final SharedPreferences prefs;
  final String baseUrl;
  final Client Function() _clientFactory;
  final Future<bool> Function() _connectivityChecker;
  final void Function(String message) _errorReporter;
  final int timeoutInSeconds = 120;

  ApiClientImpl({
    required this.prefs,
    required this.baseUrl,
    Client Function()? clientFactory,
    Future<bool> Function()? connectivityChecker,
    void Function(String message)? errorReporter,
  }) : _clientFactory = clientFactory ?? Client.new,
       _connectivityChecker = connectivityChecker ?? ConnectivityService.isConnected,
       _errorReporter = errorReporter ?? AppDialog.showToast {
    token = prefs.getString(SharedKeys.token);
    updateHeader(token ?? '', prefs.getString(SharedKeys.languageCode));
  }

  Client? _client;
  Future<void> Function()? _unauthorizedHandler;
  bool _hasHandledUnauthorized = false;
  Map<String, String> _mainHeaders = {'Content-Type': 'application/json', 'Accept': 'application/json'};

  @override
  String? token;

  @override
  void updateHeader(String token, String? languageCode) {
    this.token = token;
    if (token.isNotEmpty) {
      _hasHandledUnauthorized = false;
    }
    _mainHeaders = {
      'Content-Type': 'application/json; charset=UTF-8',
      SharedKeys.localizationKey: languageCode ?? appLanguages[0].languageCode,
    };
    if (token.isNotEmpty) {
      _mainHeaders['Authorization'] = 'Bearer $token';
    }
  }

  void setUnauthorizedHandler(Future<void> Function() handler) {
    _unauthorizedHandler = handler;
  }

  @override
  Future<void> cancelRequest() async {
    _client?.close();
    _client = null;
    debugPrint('====> API request canceled');
  }

  Future<ApiResult<Response>> _request(
    String method,
    String uri, {
    Map<String, dynamic>? body,
    Map<String, String>? headers,
    Map<String, String>? queryParams,
  }) async {
    if (!await _connectivityChecker()) {
      ConnectivityService.showOfflineDialog();
      return const Failure('No internet connection');
    }

    final Uri url = Uri.parse('$baseUrl$uri').replace(queryParameters: queryParams);
    try {
      _printData(url.toString(), body: body);
      _client = _clientFactory();
      Response response;

      final Map<String, String> requestHeaders = {..._mainHeaders, ...?headers};
      if (_isPublicAuthEndpoint(uri)) {
        requestHeaders.remove('Authorization');
      }
      switch (method) {
        case 'GET':
          response = await _client!.get(url, headers: requestHeaders);
          break;
        case 'POST':
          response = await _client!.post(url, body: jsonEncode(body), headers: requestHeaders);
          break;
        case 'PUT':
          response = await _client!.put(url, body: jsonEncode(body), headers: requestHeaders);
          break;
        case 'PATCH':
          response = await _client!.patch(url, body: jsonEncode(body), headers: requestHeaders);
          break;
        case 'DELETE':
          response = await _client!.delete(url, headers: requestHeaders);
          break;
        default:
          throw UnsupportedError('HTTP method not supported');
      }
      return _handleResponse(response);
    } catch (e) {
      return _handleException<Response>(e);
    } finally {
      _client = null;
    }
  }

  @override
  Future<ApiResult<Response>> get(
    String uri, {
    Map<String, String>? headers,
    Map<String, String>? queryParams,
  }) => _request('GET', uri, headers: headers, queryParams: queryParams);

  @override
  Future<ApiResult<Response>> post(String uri, Map<String, dynamic> body, {Map<String, String>? headers}) =>
      _request('POST', uri, body: body, headers: headers);

  @override
  Future<ApiResult<Response>> put(String uri, Map<String, dynamic> body, {Map<String, String>? headers}) =>
      _request('PUT', uri, body: body, headers: headers);

  @override
  Future<ApiResult<Response>> patch(String uri, Map<String, dynamic> body, {Map<String, String>? headers}) =>
      _request('PATCH', uri, body: body, headers: headers);

  @override
  Future<ApiResult<Response>> delete(String uri, {Map<String, String>? headers}) =>
      _request('DELETE', uri, headers: headers);

  void _printData(String url, {Map<String, dynamic>? body}) {
    debugPrint('====> API Call: $url');
    if (body != null) debugPrint('====> Body: $body');
  }

  ApiResult<Response> _handleResponse(Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return Success(response);
    }
    return _handleError(response);
  }

  Failure<Response> _handleError(Response response) {
    final String message = ApiErrorParser.parse(response.body) ?? 'Something went wrong';
    final String? errorCode = ApiErrorParser.parseErrorCode(response.body);
    final bool? userVerified = ApiErrorParser.parseUserVerified(response.body);
    _errorReporter(message);
    debugPrint(response.body);
    debugPrint(message);

    _handleUnauthorizedIfNeeded(response: response, message: message, errorCode: errorCode);

    return Failure(
      message,
      statusCode: response.statusCode,
      errorCode: errorCode,
      userVerified: userVerified,
    );
  }

  Failure<T> _handleException<T>(Object e) {
    if (e is SocketException) {
      const String message = 'Please check your internet connection';
      _errorReporter(message);
      return const Failure(message);
    } else {
      const String message = 'Something went wrong';
      _errorReporter(message);
      return Failure(message);
    }
  }

  void _handleUnauthorizedIfNeeded({
    required Response response,
    required String message,
    required String? errorCode,
  }) {
    if (_hasHandledUnauthorized ||
        !_isInvalidBearer(response: response, message: message, errorCode: errorCode)) {
      return;
    }

    _hasHandledUnauthorized = true;
    final Future<void> Function()? handler = _unauthorizedHandler;
    if (handler == null) return;
    unawaited(handler());
  }

  bool _isInvalidBearer({required Response response, required String message, required String? errorCode}) {
    if (response.statusCode != 401) return false;

    final String normalizedMessage = message.toLowerCase();
    final String normalizedCode = (errorCode ?? '').toLowerCase();
    return normalizedMessage == 'unauthenticated' ||
        normalizedMessage.contains('invalid bearer token') ||
        normalizedCode == 'unauthorizedexception';
  }

  bool _isPublicAuthEndpoint(String uri) {
    final String normalizedUri = uri.split('?').first;
    return _publicAuthEndpoints.contains(normalizedUri);
  }

  static const Set<String> _publicAuthEndpoints = <String>{
    Endpoints.authProviderRegister,
    Endpoints.authGuestSession,
    Endpoints.authLogin,
    Endpoints.authRefresh,
    Endpoints.authVerifyEmail,
    Endpoints.authResendOtp,
    Endpoints.authResendVerificationEmail,
    Endpoints.authForgotPassword,
    Endpoints.authVerifyResetOtp,
    Endpoints.authResetPassword,
  };
}
