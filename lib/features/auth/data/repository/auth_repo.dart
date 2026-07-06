import 'package:sylvia_bond_provider/core/api/api_result.dart';
import 'package:sylvia_bond_provider/imports.dart';

abstract class AuthRepo {
  Future<ApiResult<Response>> login(Map<String, dynamic> body);

  Future<ApiResult<Response>> register(Map<String, dynamic> body);

  Future<ApiResult<Response>> guestSession(Map<String, dynamic> body);

  Future<ApiResult<Response>> refresh(Map<String, dynamic> body);

  Future<ApiResult<Response>> logout();

  Future<ApiResult<Response>> me();

  Future<ApiResult<Response>> updateMe(Map<String, dynamic> body);

  Future<ApiResult<Response>> forgotPassword(Map<String, dynamic> body);

  Future<ApiResult<Response>> resendOtp(Map<String, dynamic> body);

  Future<ApiResult<Response>> resendVerificationEmail(Map<String, dynamic> body);

  Future<ApiResult<Response>> verifyResetOtp(Map<String, dynamic> body);

  Future<ApiResult<Response>> resetPassword(Map<String, dynamic> body);

  Future<ApiResult<Response>> verifyEmail(Map<String, dynamic> body);

  Future<ApiResult<Response>> changePassword(Map<String, dynamic> body);

  Future<ApiResult<Response>> sessions();

  Future<ApiResult<Response>> logoutAllSessions();

  Future<ApiResult<Response>> deleteSession(String id);

  Future<ApiResult<Response>> deleteAccount();

  Future<ApiResult<Response>> cancelDeletion();
}
