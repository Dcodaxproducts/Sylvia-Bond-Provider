enum OtpFlow {
  passwordReset('otp_verification', 'otp_verification_subtitle'),
  accountVerification('confirm_your_email', 'please_enter_the_verification_code_sent_email_address');

  const OtpFlow(this.titleKey, this.subtitleKey);

  final String titleKey;
  final String subtitleKey;
}
