import 'package:sylvia_bond_provider/imports.dart';

class ItemFormField extends StatelessWidget {
  final Key? fieldKey;
  final String labelKey;
  final String hintKey;
  final TextEditingController? controller;
  final double height;
  final int maxLines;
  final IconData? trailingIcon;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;
  final bool readOnly;

  const ItemFormField({
    this.fieldKey,
    required this.labelKey,
    required this.hintKey,
    this.controller,
    this.height = 56,
    this.maxLines = 1,
    this.trailingIcon,
    this.keyboardType,
    this.validator,
    this.readOnly = false,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(labelKey.tr, style: context.font14.copyWith(fontWeight: FontWeight.w400)),
        SizedBox(height: 10.sp),
        SizedBox(
          height: height.sp,
          child: CustomTextField(
            fieldKey: fieldKey,
            controller: controller,
            readOnly: readOnly,
            validator: validator,
            keyboardType: keyboardType,
            textInputAction: maxLines > 1 ? TextInputAction.newline : TextInputAction.next,
            maxLines: maxLines,
            hintText: hintKey.tr,
            suffixIcon: trailingIcon,
            suffixIconButton: false,
          ),
        ),
      ],
    );
  }
}
