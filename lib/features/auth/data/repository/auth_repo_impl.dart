import 'package:sylvia_bond_provider/core/api/api_client.dart';
import 'package:sylvia_bond_provider/core/api/api_result.dart';
import 'package:sylvia_bond_provider/imports.dart';

import 'auth_repo.dart';

class AuthRepoImpl implements AuthRepo {
  final ApiClient apiClient;

  const AuthRepoImpl({required this.apiClient});

  @override
  Future<ApiResult<Response>> login(Map<String, dynamic> body) async =>
      await apiClient.post(Endpoints.authLogin, body);

  @override
  Future<ApiResult<Response>> register(Map<String, dynamic> body) async =>
      await apiClient.post(Endpoints.authProviderRegister, body);

  @override
  Future<ApiResult<Response>> guestSession(Map<String, dynamic> body) async =>
      await apiClient.post(Endpoints.authGuestSession, body);

  @override
  Future<ApiResult<Response>> refresh(Map<String, dynamic> body) async =>
      await apiClient.post(Endpoints.authRefresh, body);

  @override
  Future<ApiResult<Response>> logout() async =>
      await apiClient.post(Endpoints.authLogout, <String, dynamic>{});

  @override
  Future<ApiResult<Response>> me() async => await apiClient.get(Endpoints.authMe);

  @override
  Future<ApiResult<Response>> updateMe(Map<String, dynamic> body) async =>
      await apiClient.patch(Endpoints.authMe, body);

  @override
  Future<ApiResult<Response>> forgotPassword(Map<String, dynamic> body) async =>
      await apiClient.post(Endpoints.authForgotPassword, body);

  @override
  Future<ApiResult<Response>> resendOtp(Map<String, dynamic> body) async =>
      await apiClient.post(Endpoints.authResendOtp, body);

  @override
  Future<ApiResult<Response>> resendVerificationEmail(Map<String, dynamic> body) async =>
      await apiClient.post(Endpoints.authResendVerificationEmail, body);

  @override
  Future<ApiResult<Response>> verifyResetOtp(Map<String, dynamic> body) async =>
      await apiClient.post(Endpoints.authVerifyResetOtp, body);

  @override
  Future<ApiResult<Response>> resetPassword(Map<String, dynamic> body) async =>
      await apiClient.post(Endpoints.authResetPassword, body);

  @override
  Future<ApiResult<Response>> verifyEmail(Map<String, dynamic> body) async =>
      await apiClient.post(Endpoints.authVerifyEmail, body);

  @override
  Future<ApiResult<Response>> changePassword(Map<String, dynamic> body) async =>
      await apiClient.patch(Endpoints.authChangePassword, body);

  @override
  Future<ApiResult<Response>> sessions() async => await apiClient.get(Endpoints.authSessions);

  @override
  Future<ApiResult<Response>> logoutAllSessions() async =>
      await apiClient.post(Endpoints.authLogoutAllSessions, <String, dynamic>{});

  @override
  Future<ApiResult<Response>> deleteSession(String id) async =>
      await apiClient.delete('${Endpoints.authSessions}/$id');

  @override
  Future<ApiResult<Response>> deleteAccount() async => await apiClient.delete(Endpoints.authAccount);

  @override
  Future<ApiResult<Response>> cancelDeletion() async =>
      await apiClient.post(Endpoints.authCancelDeletion, <String, dynamic>{});
}
