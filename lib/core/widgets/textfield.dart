import 'package:sylvia_bond_provider/imports.dart';

class CustomTextField extends StatefulWidget {
  final Key? fieldKey;
  final TextEditingController? controller;
  final String? labelText;
  final String? hintText;
  final IconData? prefixIcon;
  final IconData? suffixIcon;
  final bool suffixIconButton;
  final VoidCallback? onSuffixIconPressed;
  final bool obscureText;
  final bool enabled, readOnly;
  final EdgeInsetsGeometry? padding;
  final String? Function(String?)? validator;
  final void Function(String)? onChanged;
  final void Function(String?)? onSaved;
  final void Function(String)? onSubmitted;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final void Function()? onTap;
  final FocusNode? focusNode;
  final int? maxLines;
  final int? maxLength;

  const CustomTextField({
    this.fieldKey,
    this.controller,
    this.hintText,
    this.labelText,
    this.obscureText = false,
    this.enabled = true,
    this.padding,
    this.validator,
    this.onChanged,
    this.onSaved,
    this.onSubmitted,
    this.keyboardType,
    this.textInputAction,
    this.onTap,
    this.prefixIcon,
    this.suffixIcon,
    this.suffixIconButton = true,
    this.onSuffixIconPressed,
    this.focusNode,
    this.maxLines = 1,
    this.maxLength,
    super.key,
    this.readOnly = false,
  });

  @override
  State<CustomTextField> createState() => _CustomTextFieldState();
}

class _CustomTextFieldState extends State<CustomTextField> {
  late FocusNode _effectiveFocusNode;
  final ValueNotifier<bool> _isFocused = ValueNotifier<bool>(false);

  @override
  void initState() {
    super.initState();
    _effectiveFocusNode = widget.focusNode ?? FocusNode();
    _effectiveFocusNode.addListener(_handleFocusChange);
  }

  @override
  void didUpdateWidget(covariant CustomTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.focusNode != oldWidget.focusNode) {
      _effectiveFocusNode.removeListener(_handleFocusChange);
      if (oldWidget.focusNode == null) _effectiveFocusNode.dispose();
      _effectiveFocusNode = widget.focusNode ?? FocusNode();
      _effectiveFocusNode.addListener(_handleFocusChange);
    }
  }

  @override
  void dispose() {
    _effectiveFocusNode.removeListener(_handleFocusChange);
    if (widget.focusNode == null) _effectiveFocusNode.dispose();
    _isFocused.dispose();
    super.dispose();
  }

  void _handleFocusChange() {
    if (_isFocused.value != _effectiveFocusNode.hasFocus) {
      _isFocused.value = _effectiveFocusNode.hasFocus;
    }
  }

  BorderSide _resolveThemeBorderSide({required bool hasError}) {
    final InputDecorationThemeData inputTheme = context.theme.inputDecorationTheme;
    final InputBorder? resolved;
    if (hasError && _isFocused.value) {
      resolved = inputTheme.focusedErrorBorder;
    } else if (hasError) {
      resolved = inputTheme.errorBorder;
    } else if (_isFocused.value) {
      resolved = inputTheme.focusedBorder;
    } else if (!widget.enabled) {
      resolved = inputTheme.disabledBorder;
    } else {
      resolved = inputTheme.enabledBorder;
    }

    return resolved?.borderSide ?? const BorderSide();
  }

  @override
  Widget build(BuildContext context) {
    final bool hasLabel = widget.labelText != null;

    if (!hasLabel) {
      return Padding(padding: widget.padding ?? EdgeInsets.zero, child: _field(context));
    }

    final InputDecorationThemeData inputTheme = context.theme.inputDecorationTheme;
    final TextStyle errorStyle =
        inputTheme.errorStyle ?? TextStyle(fontSize: 12.sp, color: context.theme.colorScheme.error);

    return Padding(
      padding: widget.padding ?? EdgeInsetsDirectional.only(top: 12.sp),
      child: ValueListenableBuilder<bool>(
        valueListenable: _isFocused,
        builder: (BuildContext context, bool focused, Widget? child) => FormField<String>(
          validator: widget.validator != null
              ? (String? value) => widget.validator!(widget.controller?.text)
              : null,
          builder: (FormFieldState<String> state) {
            final borderSide = _resolveThemeBorderSide(hasError: state.hasError);

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GestureDetector(
                  onTap: widget.enabled ? _effectiveFocusNode.requestFocus : null,
                  behavior: HitTestBehavior.opaque,
                  child: Container(
                    decoration: ShapeDecoration(
                      color: inputTheme.fillColor,
                      shape: AppRadius.r16Shape.copyWith(side: borderSide),
                    ),
                    child: Row(
                      children: [
                        if (widget.prefixIcon != null)
                          Padding(
                            padding: EdgeInsetsDirectional.only(start: 16.sp),
                            child: Icon(
                              widget.prefixIcon,
                              size: 24.sp,
                              color: context.theme.colorScheme.secondary,
                            ),
                          ),

                        Expanded(
                          child: Padding(
                            padding: EdgeInsetsDirectional.only(
                              start: widget.prefixIcon != null ? 12.sp : 16.sp,
                              end: widget.suffixIcon != null ? 0 : 16.sp,
                              top: 12.sp,
                              bottom: 12.sp,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  widget.labelText!,
                                  style: context.font12.copyWith(fontWeight: FontWeight.w500),
                                ),
                                SizedBox(height: 6.sp),

                                TextFormField(
                                  key: widget.fieldKey,
                                  readOnly: widget.readOnly,
                                  onTapOutside: (PointerDownEvent event) => FocusScope.of(context).unfocus(),
                                  controller: widget.controller,
                                  obscureText: widget.obscureText,
                                  enabled: widget.enabled,
                                  onChanged: widget.onChanged,
                                  onFieldSubmitted: widget.onSubmitted,
                                  onSaved: widget.onSaved,
                                  keyboardType: widget.keyboardType,
                                  textInputAction: widget.textInputAction,
                                  onTap: widget.onTap,
                                  focusNode: _effectiveFocusNode,
                                  maxLines: widget.maxLines,
                                  maxLength: widget.maxLength,
                                  style: context.font14.copyWith(fontWeight: FontWeight.normal),
                                  decoration: InputDecoration(
                                    hintText: widget.hintText,
                                    isDense: true,
                                    contentPadding: EdgeInsets.zero,
                                    border: InputBorder.none,
                                    enabledBorder: InputBorder.none,
                                    focusedBorder: InputBorder.none,
                                    disabledBorder: InputBorder.none,
                                    errorBorder: InputBorder.none,
                                    focusedErrorBorder: InputBorder.none,
                                    filled: false,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        if (widget.suffixIcon != null)
                          Padding(
                            padding: EdgeInsetsDirectional.only(end: 16.sp),
                            child: Icon(
                              widget.suffixIcon,
                              size: 24.sp,
                              color: context.theme.colorScheme.secondary,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),

                if (state.hasError)
                  Padding(
                    padding: EdgeInsetsDirectional.only(start: 12.sp, top: 4.sp),
                    child: Text(state.errorText!, style: errorStyle),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  TextFormField _field(BuildContext context) {
    return TextFormField(
      key: widget.fieldKey,
      readOnly: widget.readOnly,
      onTapOutside: (PointerDownEvent event) => FocusScope.of(context).unfocus(),
      controller: widget.controller,
      obscureText: widget.obscureText,
      enabled: widget.enabled,
      validator: widget.validator,
      onChanged: widget.onChanged,
      onFieldSubmitted: widget.onSubmitted,
      onSaved: widget.onSaved,
      keyboardType: widget.keyboardType,
      textInputAction: widget.textInputAction,
      onTap: widget.onTap,
      focusNode: _effectiveFocusNode,
      maxLines: widget.maxLines,
      maxLength: widget.maxLength,
      decoration: InputDecoration(
        enabled: widget.enabled,
        prefixIcon: widget.prefixIcon != null
            ? Icon(widget.prefixIcon, size: 20.sp, color: context.theme.hintColor)
            : null,
        suffixIcon: widget.suffixIcon != null ? _suffixIcon(context) : null,
        hintText: widget.hintText,
      ),
      style: context.font14.copyWith(fontWeight: FontWeight.normal),
    );
  }

  Widget _suffixIcon(BuildContext context) {
    if (!widget.suffixIconButton || widget.onSuffixIconPressed == null) {
      return Icon(widget.suffixIcon, size: 20.sp, color: context.theme.hintColor);
    }

    return Padding(
      padding: EdgeInsets.all(6.sp),
      child: IconButton(
        visualDensity: const VisualDensity(horizontal: -4, vertical: -4),
        style: IconButton.styleFrom(
          backgroundColor: context.theme.primaryColor,
          shape: AppRadius.r8Shape,
          padding: EdgeInsets.all(4.sp),
          minimumSize: Size(24.sp, 24.sp),
        ),
        onPressed: widget.onSuffixIconPressed,
        icon: Icon(widget.suffixIcon, size: 20.sp, color: context.theme.colorScheme.onPrimary),
      ),
    );
  }
}

class CustomDropDown extends StatelessWidget {
  final List<DropdownMenuItem<dynamic>> items;
  final Function(dynamic) onChanged;
  final String? labelText;
  final String? hintText;
  const CustomDropDown({
    required this.items,
    this.labelText,
    required this.onChanged,
    this.hintText,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        if (labelText != null) ...[
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Text(labelText ?? '', style: context.font12),
          ),
          SizedBox(height: 8.sp),
        ],
        DropdownButtonFormField(
          decoration: InputDecoration(labelText: hintText),
          dropdownColor: context.theme.cardColor,
          style: context.font14,
          items: items,
          onChanged: onChanged,
        ),
      ],
    );
  }
}
