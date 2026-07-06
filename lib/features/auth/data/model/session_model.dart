import 'user_model.dart';

class SessionModel {
  final String? accessToken;
  final String? refreshToken;
  final String? role;
  final List<String> capabilities;
  final UserModel? user;

  const SessionModel({
    this.accessToken,
    this.refreshToken,
    this.role,
    this.capabilities = const <String>[],
    this.user,
  });

  factory SessionModel.fromJson(Map<String, dynamic> json) {
    final dynamic user = json['user'];
    final dynamic capabilities = json['capabilities'];
    final Map<String, dynamic>? tokens = _readMap(json['tokens']);
    return SessionModel(
      accessToken:
          _readString(tokens, const <String>['accessToken', 'token', 'access_token']) ??
          _readString(json, const <String>['accessToken', 'token', 'access_token']),
      refreshToken:
          _readString(tokens, const <String>['refreshToken', 'refresh_token']) ??
          _readString(json, const <String>['refreshToken', 'refresh_token']),
      role: json['role']?.toString(),
      capabilities: capabilities is List
          ? capabilities.map((dynamic item) => item.toString()).toList()
          : const <String>[],
      user: user is Map<String, dynamic> ? UserModel.fromJson(user) : null,
    );
  }

  bool get isProvider {
    final String normalizedRole = (role ?? user?.role ?? '').toUpperCase();
    return normalizedRole == 'PROVIDER';
  }

  static Map<String, dynamic>? _readMap(dynamic value) {
    return value is Map<String, dynamic> ? value : null;
  }

  static String? _readString(Map<String, dynamic>? json, List<String> keys) {
    if (json == null) return null;

    for (final String key in keys) {
      final dynamic value = json[key];
      if (value is String && value.isNotEmpty) return value;
    }
    return null;
  }
}
