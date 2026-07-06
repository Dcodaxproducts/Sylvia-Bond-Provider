import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:toastification/toastification.dart';

enum AppToastType { info, error, success }

class AppToast {
  AppToast._();

  static void show({required AppToastType type, required String message, BuildContext? context}) {
    toastification.show(
      context: context,
      type: _toastificationType(type),
      style: ToastificationStyle.fillColored,
      alignment: Alignment.bottomCenter,
      autoCloseDuration: const Duration(seconds: 3),
      showProgressBar: false,
      dragToClose: true,
      closeOnClick: true,
      title: Text(message.tr),
    );
  }

  static void info(String message, {BuildContext? context}) =>
      show(type: AppToastType.info, message: message, context: context);

  static void error(String message, {BuildContext? context}) =>
      show(type: AppToastType.error, message: message, context: context);

  static void success(String message, {BuildContext? context}) =>
      show(type: AppToastType.success, message: message, context: context);

  static ToastificationType _toastificationType(AppToastType type) {
    switch (type) {
      case AppToastType.info:
        return ToastificationType.info;
      case AppToastType.error:
        return ToastificationType.error;
      case AppToastType.success:
        return ToastificationType.success;
    }
  }
}
