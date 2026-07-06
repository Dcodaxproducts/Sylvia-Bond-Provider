import 'package:sylvia_bond_provider/imports.dart';

class AuthScreenShell extends StatelessWidget {
  final Widget? top;
  final List<Widget> children;
  final List<Widget> bottomChildren;
  final CrossAxisAlignment crossAxisAlignment;

  const AuthScreenShell({
    required this.children,
    this.top,
    this.bottomChildren = const <Widget>[],
    this.crossAxisAlignment = CrossAxisAlignment.start,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            return SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Padding(
                    padding: _screenPadding(),
                    child: Column(
                      crossAxisAlignment: crossAxisAlignment,
                      children: <Widget>[
                        if (top != null) ...<Widget>[top!, SizedBox(height: 34.sp)],
                        ...children,
                        if (bottomChildren.isNotEmpty) ...<Widget>[const Spacer(), ...bottomChildren],
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  EdgeInsets _screenPadding() {
    if (top == null) return AppPadding.screen;
    return AppPadding.only(left: 16, top: 12, right: 24, bottom: 24);
  }
}
