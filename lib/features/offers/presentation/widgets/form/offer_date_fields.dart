import 'package:sylvia_bond_provider/imports.dart';

class OfferDateFields extends StatefulWidget {
  final ValueNotifier<DateTime?> startDate;
  final ValueNotifier<DateTime?> endDate;

  const OfferDateFields({required this.startDate, required this.endDate, super.key});

  @override
  State<OfferDateFields> createState() => _OfferDateFieldsState();
}

class _OfferDateFieldsState extends State<OfferDateFields> {
  final TextEditingController _startDateController = TextEditingController();
  final TextEditingController _endDateController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _hydrateControllers();
  }

  @override
  void didUpdateWidget(covariant OfferDateFields oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.startDate != widget.startDate || oldWidget.endDate != widget.endDate) {
      _hydrateControllers();
    }
  }

  @override
  void dispose() {
    _startDateController.dispose();
    _endDateController.dispose();
    super.dispose();
  }

  void _hydrateControllers() {
    final DateTime? startDate = widget.startDate.value;
    final DateTime? endDate = widget.endDate.value;
    _startDateController.text = startDate == null ? '' : _formatDate(startDate);
    _endDateController.text = endDate == null ? '' : _formatDate(endDate);
  }

  Future<void> _pickDate({
    required ValueNotifier<DateTime?> notifier,
    required TextEditingController controller,
  }) async {
    final DateTime now = DateTime.now();
    final DateTime initialDate = notifier.value ?? now;
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(now.year - 1, now.month, now.day),
      lastDate: DateTime(now.year + 3, now.month, now.day),
    );
    if (pickedDate == null) return;

    notifier.value = pickedDate;
    controller.text = _formatDate(pickedDate);
  }

  String _formatDate(DateTime date) {
    final String month = date.month.toString().padLeft(2, '0');
    final String day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          child: _OfferDateField(
            fieldKey: const ValueKey<String>('start_date_field'),
            labelKey: 'start_date',
            hintKey: 'start_date_hint',
            controller: _startDateController,
            validator: (String? value) => AppFormValidator.required(value, fieldKey: 'start_date'),
            onTap: () => _pickDate(notifier: widget.startDate, controller: _startDateController),
          ),
        ),
        SizedBox(width: 14.sp),
        Expanded(
          child: _OfferDateField(
            fieldKey: const ValueKey<String>('end_date_field'),
            labelKey: 'end_date',
            hintKey: 'end_date_hint',
            controller: _endDateController,
            onTap: () => _pickDate(notifier: widget.endDate, controller: _endDateController),
          ),
        ),
      ],
    );
  }
}

class _OfferDateField extends StatelessWidget {
  final Key fieldKey;
  final String labelKey;
  final String hintKey;
  final TextEditingController controller;
  final String? Function(String?)? validator;
  final VoidCallback onTap;

  const _OfferDateField({
    required this.fieldKey,
    required this.labelKey,
    required this.hintKey,
    required this.controller,
    required this.onTap,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(labelKey.tr, style: context.font14.copyWith(fontWeight: FontWeight.w600)),
        SizedBox(height: 8.sp),
        SizedBox(
          height: 54.sp,
          child: CustomTextField(
            fieldKey: fieldKey,
            controller: controller,
            hintText: hintKey.tr,
            prefixIcon: Iconsax.calendar,
            readOnly: true,
            validator: validator,
            onTap: onTap,
          ),
        ),
      ],
    );
  }
}
