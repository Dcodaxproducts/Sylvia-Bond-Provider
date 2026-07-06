import 'package:get/get.dart';

class AppFormValidator {
  AppFormValidator._();

  static String? required(String? value, {String fieldKey = 'field'}) {
    if (value == null || value.trim().isEmpty) {
      return 'validation_required'.trParams(<String, String>{'field': fieldKey.tr});
    }
    return null;
  }

  static String? email(String? value) {
    final String? requiredMessage = required(value, fieldKey: 'email');
    if (requiredMessage != null) return requiredMessage;

    final String email = value!.trim();
    final RegExp emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    if (!emailRegex.hasMatch(email)) return 'validation_email'.tr;
    return null;
  }

  static String? password(String? value) {
    final String? requiredMessage = required(value, fieldKey: 'password');
    if (requiredMessage != null) return requiredMessage;

    if (value!.length < 8) return 'validation_password_min'.tr;
    return null;
  }

  static String? confirmPassword(String? value, String password) {
    final String? requiredMessage = required(value, fieldKey: 'confirm_password');
    if (requiredMessage != null) return requiredMessage;

    if (value != password) return 'passwords_do_not_match'.tr;
    return null;
  }
}
