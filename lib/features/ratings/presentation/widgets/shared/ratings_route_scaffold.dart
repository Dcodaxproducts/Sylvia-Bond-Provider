import 'package:sylvia_bond_provider/imports.dart';

class RatingsRouteScaffold extends StatelessWidget {
  final Key? screenKey;
  final String titleKey;
  final List<Widget> children;
  final EdgeInsetsGeometry? padding;
  final Widget? bottomNavigationBar;

  const RatingsRouteScaffold({
    required this.titleKey,
    required this.children,
    this.screenKey,
    this.padding,
    this.bottomNavigationBar,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: screenKey,
      backgroundColor: context.theme.scaffoldBackgroundColor,
      extendBody: bottomNavigationBar != null,
      appBar: AppRouteAppBar(titleKey: titleKey, onBack: AppNav.back),
      bottomNavigationBar: bottomNavigationBar,
      body: CustomScrollView(
        slivers: <Widget>[
          SliverPadding(
            padding: padding ?? AppPadding.screen.copyWith(bottom: 28.sp),
            sliver: SliverList(delegate: SliverChildListDelegate(<Widget>[...children])),
          ),
        ],
      ),
    );
  }
}
