class ResetPasswordRequestModel {
  final String email;
  final String otp;
  final String newPassword;

  const ResetPasswordRequestModel({required this.email, required this.otp, required this.newPassword});

  Map<String, dynamic> toJson() => <String, dynamic>{'email': email, 'otp': otp, 'newPassword': newPassword};
}
