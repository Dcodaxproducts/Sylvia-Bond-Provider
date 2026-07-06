import 'package:sylvia_bond_provider/imports.dart';

class PrimaryBackButton extends StatelessWidget {
  const PrimaryBackButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(14.sp),
      child: IconButtonTheme(
        data: IconButtonThemeData(
          style: ButtonStyle(
            padding: WidgetStatePropertyAll(EdgeInsets.all(8.sp)),
            shape: MaterialStateProperty.all(
              RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10.sp),
                side: BorderSide(color: context.theme.dividerColor, width: 2.sp),
              ),
            ),
          ),
        ),
        child: IconButton(icon: const Icon(Iconsax.arrow_left), onPressed: () => Navigator.maybePop(context)),
      ),
    );
  }
}
