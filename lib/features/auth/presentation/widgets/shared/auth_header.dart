import 'package:sylvia_bond_provider/features/auth/presentation/widgets/shared/logo_widget.dart';
import 'package:sylvia_bond_provider/imports.dart';

class AuthHeader extends StatelessWidget {
  final bool showLogo;
  final String titleKey;
  final String subtitleKey;

  const AuthHeader({required this.titleKey, required this.subtitleKey, this.showLogo = true, super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        if (showLogo) ...<Widget>[const LogoWidget(), SizedBox(height: 58.sp)],
        Text(titleKey.tr, style: context.font26.copyWith(fontWeight: FontWeight.w700)),
        SizedBox(height: 8.sp),
        Text(subtitleKey.tr, style: context.font14.copyWith(color: context.theme.hintColor)),
      ],
    );
  }
}
