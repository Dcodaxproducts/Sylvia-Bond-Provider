import 'package:sylvia_bond_provider/imports.dart';

class PayoutRouteScaffold extends StatelessWidget {
  final Key? screenKey;
  final String titleKey;
  final List<Widget> children;
  final EdgeInsetsGeometry? padding;
  final Widget? floatingActionButton;

  const PayoutRouteScaffold({
    required this.titleKey,
    required this.children,
    this.screenKey,
    this.padding,
    this.floatingActionButton,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: screenKey,
      backgroundColor: context.theme.scaffoldBackgroundColor,
      appBar: AppRouteAppBar(titleKey: titleKey, onBack: AppNav.back),
      floatingActionButton: floatingActionButton,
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
