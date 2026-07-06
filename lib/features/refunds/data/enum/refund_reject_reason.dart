enum RefundRejectReason {
  itemDeliveredAsDescribed('item_delivered_as_described', 'ITEM_DELIVERED_AS_DESCRIBED'),
  noDamageEvidence('no_damage_evidence', 'NO_DAMAGE_EVIDENCE'),
  refundWindowExpired('refund_window_expired', 'REFUND_WINDOW_EXPIRED'),
  notCoveredByPolicy('not_covered_by_policy', 'NOT_COVERED_BY_POLICY'),
  other('other', 'OTHER');

  const RefundRejectReason(this.labelKey, this.apiValue);

  final String labelKey;
  final String apiValue;
}
