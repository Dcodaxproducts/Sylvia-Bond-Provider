import 'dart:convert';

import 'package:sylvia_bond_provider/core/api/api_client.dart';
import 'package:sylvia_bond_provider/imports.dart';

import '../model/models.dart';
import 'session_repo.dart';

class SessionRepoImpl implements SessionRepo {
  final SharedPreferences prefs;
  final ApiClient apiClient;

  const SessionRepoImpl({required this.prefs, required this.apiClient});

  @override
  String? get refreshToken => prefs.getString(SharedKeys.refreshToken);

  @override
  bool get rememberMe => prefs.getBool(SharedKeys.rememberLogin) ?? false;

  @override
  String get rememberedEmail => prefs.getString(SharedKeys.rememberedEmail) ?? '';

  @override
  String get rememberedPassword => prefs.getString(SharedKeys.rememberedPassword) ?? '';

  @override
  Future<void> saveSession(SessionModel session) async {
    if (session.accessToken != null) {
      await prefs.setString(SharedKeys.token, session.accessToken!);
      apiClient.updateHeader(session.accessToken!, _languageCode);
    }
    if (session.refreshToken != null) {
      await prefs.setString(SharedKeys.refreshToken, session.refreshToken!);
    }
    if (session.user != null) {
      await prefs.setString(SharedKeys.authUser, jsonEncode(session.user!.toJson()));
    }
  }

  @override
  Future<void> clearSession() async {
    await prefs.remove(SharedKeys.token);
    await prefs.remove(SharedKeys.refreshToken);
    await prefs.remove(SharedKeys.authUser);
    apiClient.updateHeader('', _languageCode);
  }

  @override
  Future<void> setRememberMe(bool value) async {
    await prefs.setBool(SharedKeys.rememberLogin, value);
    if (value) return;

    await prefs.remove(SharedKeys.rememberedEmail);
    await prefs.remove(SharedKeys.rememberedPassword);
  }

  @override
  Future<void> saveRememberedCredentials({required String email, required String password}) async {
    if (!rememberMe) {
      await prefs.remove(SharedKeys.rememberedEmail);
      await prefs.remove(SharedKeys.rememberedPassword);
      return;
    }

    await prefs.setString(SharedKeys.rememberedEmail, email);
    await prefs.setString(SharedKeys.rememberedPassword, password);
  }

  String get _languageCode => prefs.getString(SharedKeys.languageCode) ?? '';
}
