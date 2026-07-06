enum RefundAction {
  approve('approve_refund', 'APPROVE'),
  reject('reject_refund', 'REJECT');

  const RefundAction(this.labelKey, this.apiValue);

  final String labelKey;
  final String apiValue;
}
