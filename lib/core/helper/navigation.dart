import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sylvia_bond_provider/features/dashboard/presentation/view/dashboard_screen.dart';

class AppNav {
  AppNav._();

  static const Duration _duration = Duration(seconds: 1);

  static Future<T?> push<T>(Widget child) async {
    return await Get.to(() => child, duration: _duration, routeName: _routeName(child));
  }

  static Future<T?> pushReplacement<T>(Widget child) async {
    return await Get.off(() => child, duration: _duration, routeName: _routeName(child));
  }

  static Future<T?> pushAndRemoveUntil<T>(Widget child) async {
    return await Get.offAll(() => child, duration: _duration, routeName: _routeName(child));
  }

  static void back<T>({T? result}) => Get.back(result: result);

  static Future<T?> offAll<T>(Widget child) async {
    return await Get.offAll(() => child, duration: _duration, routeName: _routeName(child));
  }

  static Future<T?> goToHomePage<T>() async {
    return await Get.off(
      () => const DashboardScreen(),
      duration: _duration,
      routeName: _routeName(const DashboardScreen()),
    );
  }

  /// Convert widget to route name
  static String _routeName(Widget widget) {
    String className = widget.runtimeType.toString();
    if (className.endsWith('Screen')) {
      className = className.replaceAll('Screen', '');
    }
    return className.toLowerCase();
  }
}
