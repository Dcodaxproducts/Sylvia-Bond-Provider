import 'session_model.dart';

class LoginResultModel {
  final SessionModel? session;
  final bool emailNotVerified;

  const LoginResultModel({this.session, this.emailNotVerified = false});

  bool get loggedIn => session != null;
}
