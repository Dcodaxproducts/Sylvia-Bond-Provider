enum OfferDiscountType {
  percentage('percentage', 'PERCENTAGE'),
  fixed('fixed', 'FIXED_AMOUNT');

  const OfferDiscountType(this.labelKey, this.apiValue);

  final String labelKey;
  final String apiValue;
}
