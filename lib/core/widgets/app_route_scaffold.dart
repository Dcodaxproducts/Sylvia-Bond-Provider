import 'package:sylvia_bond_provider/imports.dart';

class AppRouteScaffold extends StatelessWidget {
  final String titleKey;
  final Widget child;
  final Widget? bottomNavigationBar;

  const AppRouteScaffold({required this.titleKey, required this.child, this.bottomNavigationBar, super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.theme.scaffoldBackgroundColor,
      appBar: AppBar(
        leading: const BackButton(onPressed: AppNav.back),
        title: Text(titleKey.tr, style: context.font16.copyWith(fontWeight: FontWeight.w600)),
      ),
      body: child,
      bottomNavigationBar: bottomNavigationBar,
    );
  }
}
