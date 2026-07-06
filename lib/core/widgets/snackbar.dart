import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:sylvia_bond_provider/core/widgets/app_toast.dart';

class AppDialog {
  AppDialog._();

  static Future<T?> showLoading<T>() => SmartDialog.showLoading<T>();

  static Future<void> hideLoading<T>() => SmartDialog.dismiss<T>();

  static void showToast(String text, {AppToastType type = AppToastType.error}) {
    AppToast.show(type: type, message: text);
  }
}
