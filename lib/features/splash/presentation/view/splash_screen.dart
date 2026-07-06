import 'package:sylvia_bond_provider/features/auth/presentation/view/login.dart';
import 'package:sylvia_bond_provider/features/dashboard/presentation/view/dashboard_screen.dart';
import 'package:sylvia_bond_provider/features/splash/presentation/controller/splash_controller.dart';

import '../../../../imports.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 2), () async {
      if (!mounted) return;
      final bool restored = await SplashController.find.restoreAuthSession();
      if (!mounted) return;
      final Widget nextScreen = restored ? const DashboardScreen() : const LoginScreen();
      AppNav.pushReplacement(nextScreen);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(gradient: AppColors.primaryGradient),
        child: Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(Images.logo, width: 84.sp, height: 84.sp),
              SizedBox(width: 10.sp),
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppConstants.appName,
                    style: context.font28.copyWith(
                      fontWeight: FontWeight.w700,
                      color: context.theme.colorScheme.onPrimary,
                    ),
                  ),
                  Text(
                    'provider_splash_tagline'.tr,
                    style: context.font14.copyWith(color: context.theme.hintColor),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
