import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:get/get.dart';
import 'package:sylvia_bond_provider/features/auth/domain/binding/auth_binding.dart';
import 'package:sylvia_bond_provider/features/business_info/domain/binding/business_info_binding.dart';
import 'package:sylvia_bond_provider/features/categories/domain/binding/category_binding.dart';
import 'package:sylvia_bond_provider/features/chat/domain/binding/chat_binding.dart';
import 'package:sylvia_bond_provider/features/dashboard/domain/binding/dashboard_binding.dart';
import 'package:sylvia_bond_provider/features/documents/domain/binding/documents_binding.dart';
import 'package:sylvia_bond_provider/features/history/domain/binding/history_binding.dart';
import 'package:sylvia_bond_provider/features/home/domain/binding/home_binding.dart';
import 'package:sylvia_bond_provider/features/items/domain/binding/items_binding.dart';
import 'package:sylvia_bond_provider/features/notifications/domain/binding/notifications_binding.dart';
import 'package:sylvia_bond_provider/features/offers/domain/binding/offers_binding.dart';
import 'package:sylvia_bond_provider/features/orders/domain/binding/orders_binding.dart';
import 'package:sylvia_bond_provider/features/payouts/domain/binding/payouts_binding.dart';
import 'package:sylvia_bond_provider/features/profile/domain/binding/profile_binding.dart';
import 'package:sylvia_bond_provider/features/ratings/domain/binding/ratings_binding.dart';
import 'package:sylvia_bond_provider/features/refunds/domain/binding/refunds_binding.dart';
import 'package:sylvia_bond_provider/features/settings/domain/binding/settings_binding.dart';
import 'package:sylvia_bond_provider/features/support/domain/binding/support_binding.dart';
import 'package:sylvia_bond_provider/features/auth/domain/service/auth_service.dart';
import 'package:sylvia_bond_provider/features/auth/presentation/view/login.dart';
import 'package:sylvia_bond_provider/features/theme/domain/binding/theme_binding.dart';
import 'package:sylvia_bond_provider/features/uploads/domain/binding/uploads_binding.dart';
import 'package:sylvia_bond_provider/core/utils/app_constants.dart';
import 'package:sylvia_bond_provider/core/helper/navigation.dart';
import '../../features/splash/domain/binding/splash_binding.dart';
import '../../features/language/domain/binding/language_binding.dart';

import '../api/api_client_impl.dart';
import '../api/api_client.dart';
import '../../features/language/data/model/language.dart';

Future<Map<String, Map<String, String>>> init() async {
  // Core
  final SharedPreferences sharedPreferences = await SharedPreferences.getInstance();
  Get.lazyPut<SharedPreferences>(() => sharedPreferences);
  final ApiClientImpl apiClient = ApiClientImpl(prefs: Get.find(), baseUrl: AppConstants.baseUrl);
  Get.lazyPut<ApiClient>(() => apiClient);

  final List<Bindings> bindings = [
    ThemeBinding(),
    LanguageBinding(),
    CategoryBinding(),
    AuthBinding(),
    SplashBinding(),
    UploadsBinding(),
    ProfileBinding(),
    BusinessInfoBinding(),
    DocumentsBinding(),
    NotificationsBinding(),
    HomeBinding(),
    ItemsBinding(),
    OffersBinding(),
    OrdersBinding(),
    HistoryBinding(),
    SettingsBinding(),
    PayoutsBinding(),
    RatingsBinding(),
    ChatBinding(),
    RefundsBinding(),
    SupportBinding(),
    DashboardBinding(),
  ];
  for (Bindings binding in bindings) {
    binding.dependencies();
  }

  apiClient.setUnauthorizedHandler(() async {
    if (Get.isRegistered<AuthService>()) {
      await Get.find<AuthService>().clearSession();
    }
    final String currentRoute = Get.currentRoute.toLowerCase();
    if (!currentRoute.endsWith('login')) {
      await AppNav.pushAndRemoveUntil(const LoginScreen());
    }
  });

  // Retrieving localized data
  return await _loadLanguages();
}

Future<Map<String, Map<String, String>>> _loadLanguages() async {
  final Map<String, Map<String, String>> languages = {};

  //
  for (LanguageModel languageModel in appLanguages) {
    final String jsonStringValues = await rootBundle.loadString(
      'assets/languages/${languageModel.languageCode}.json',
    );
    final Map<String, dynamic> mappedJson = jsonDecode(jsonStringValues);
    final Map<String, String> json = {};
    mappedJson.forEach((key, value) {
      json[key] = value.toString();
    });
    languages['${languageModel.languageCode}_${languageModel.countryCode}'] = json;
  }
  return languages;
}
