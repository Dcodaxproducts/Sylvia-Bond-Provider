import 'package:sylvia_bond_provider/core/widgets/app_route_scaffold.dart';
import 'package:sylvia_bond_provider/features/settings/presentation/widgets/password/change_password_form.dart';
import 'package:sylvia_bond_provider/imports.dart';

class ChangePasswordScreen extends StatelessWidget {
  const ChangePasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppRouteScaffold(
      titleKey: 'change_password',
      child: SingleChildScrollView(padding: AppPadding.screen, child: const ChangePasswordForm()),
    );
  }
}
