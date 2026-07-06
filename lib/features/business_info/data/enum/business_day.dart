enum BusinessDay {
  monday('MONDAY', 'monday'),
  tuesday('TUESDAY', 'tuesday'),
  wednesday('WEDNESDAY', 'wednesday'),
  thursday('THURSDAY', 'thursday'),
  friday('FRIDAY', 'friday'),
  saturday('SATURDAY', 'saturday'),
  sunday('SUNDAY', 'sunday');

  const BusinessDay(this.apiValue, this.labelKey);

  final String apiValue;
  final String labelKey;
}
