import 'package:sylvia_bond_provider/imports.dart';

class PrimarySwitch extends StatelessWidget {
  const PrimarySwitch({super.key, required ValueNotifier<bool> enabled, this.onChanged}) : _enabled = enabled;

  final ValueNotifier<bool> _enabled;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 40.sp,
      height: 24.sp,
      child: Transform.scale(
        scale: 0.615,
        child: Switch(
          value: _enabled.value,
          onChanged: (bool v) {
            _enabled.value = v;
            onChanged?.call(v);
          },
        ),
      ),
    );
  }
}
