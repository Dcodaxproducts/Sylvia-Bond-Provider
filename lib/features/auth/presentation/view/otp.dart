import 'dart:async';

import 'package:flutter/services.dart';
import 'package:pinput/pinput.dart';
import 'package:sylvia_bond_provider/features/auth/data/enum/otp_flow.dart';
import 'package:sylvia_bond_provider/features/auth/presentation/controller/auth_controller.dart';
import 'package:sylvia_bond_provider/features/auth/presentation/view/login.dart';
import 'package:sylvia_bond_provider/features/auth/presentation/view/reset_screen.dart';
import 'package:sylvia_bond_provider/features/auth/presentation/view/success_screen.dart';
import 'package:sylvia_bond_provider/features/auth/presentation/widgets/shared/auth_back_button.dart';
import 'package:sylvia_bond_provider/features/auth/presentation/widgets/shared/auth_header.dart';
import 'package:sylvia_bond_provider/features/auth/presentation/widgets/shared/auth_screen_shell.dart';
import 'package:sylvia_bond_provider/imports.dart';

class OtpScreen extends StatefulWidget {
  final OtpFlow flow;
  final String? email;

  const OtpScreen({this.flow = OtpFlow.accountVerification, this.email, super.key});

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  static const int _otpLength = 6;
  static const int _resendCooldownSeconds = 59;

  final TextEditingController _pinController = TextEditingController();
  final FocusNode _pinFocusNode = FocusNode();
  final ValueNotifier<int> _remainingSeconds = ValueNotifier<int>(_resendCooldownSeconds);
  Timer? _resendTimer;

  @override
  void initState() {
    super.initState();
    _startResendTimer();
  }

  @override
  void dispose() {
    _resendTimer?.cancel();
    _remainingSeconds.dispose();
    _pinController.dispose();
    _pinFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AuthScreenShell(
      top: const AuthBackButton(),
      bottomChildren: <Widget>[
        GetBuilder<AuthController>(
          builder: (AuthController controller) => PrimaryButton(
            text: 'verify',
            isLoading: widget.flow == OtpFlow.accountVerification && controller.isLoading,
            onPressed: () async => await _verify(controller),
          ),
        ),
        SizedBox(height: 142.sp),
      ],
      children: <Widget>[
        AuthHeader(titleKey: widget.flow.titleKey, subtitleKey: widget.flow.subtitleKey),
        SizedBox(height: 24.sp),
        Center(
          child: Pinput(
            length: _otpLength,
            controller: _pinController,
            focusNode: _pinFocusNode,
            keyboardType: TextInputType.number,
            inputFormatters: <TextInputFormatter>[FilteringTextInputFormatter.digitsOnly],
            defaultPinTheme: _pinTheme(context),
            focusedPinTheme: _pinTheme(context).copyWith(
              decoration: _pinDecoration(context).copyWith(
                border: Border.all(color: context.theme.primaryColor, width: 1.5.sp),
              ),
            ),
          ),
        ),
        SizedBox(height: 24.sp),
        Center(
          child: ValueListenableBuilder<int>(
            valueListenable: _remainingSeconds,
            builder: (BuildContext context, int seconds, _) {
              final bool canResend = seconds == 0;
              return Wrap(
                alignment: WrapAlignment.center,
                children: <Widget>[
                  Text(
                    'didnt_receive_code'.tr,
                    style: context.font14.copyWith(color: context.theme.hintColor),
                  ),
                  GetBuilder<AuthController>(
                    builder: (AuthController controller) => GestureDetector(
                      onTap: canResend && !controller.isLoading
                          ? () async => await _resendOtp(controller)
                          : null,
                      child: Text(
                        'resend_code'.tr,
                        style: context.font14.copyWith(
                          color: canResend ? context.theme.primaryColor : context.theme.disabledColor,
                          decoration: TextDecoration.underline,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        SizedBox(height: 8.sp),
        Center(
          child: ValueListenableBuilder<int>(
            valueListenable: _remainingSeconds,
            builder: (BuildContext context, int seconds, _) => Text(
              'resend_code_timer'.trParams(<String, String>{'time': _formatDuration(seconds)}),
              style: context.font14.copyWith(color: context.theme.hintColor),
            ),
          ),
        ),
      ],
    );
  }

  PinTheme _pinTheme(BuildContext context) {
    return PinTheme(
      width: 44.sp,
      height: 56.sp,
      textStyle: context.font18,
      decoration: _pinDecoration(context),
    );
  }

  BoxDecoration _pinDecoration(BuildContext context) {
    return BoxDecoration(
      color: context.theme.primaryColor.withValues(alpha: 0.07),
      borderRadius: AppRadius.r12,
    );
  }

  Future<void> _resendOtp(AuthController controller) async {
    if (widget.flow == OtpFlow.passwordReset) {
      final bool resent = await controller.resendPasswordResetOtp(email: widget.email);
      if (!resent) return;
      _pinController.clear();
      _startResendTimer();
      return;
    }

    final bool resent = await controller.resendOtp();
    if (!resent) return;
    _pinController.clear();
    _startResendTimer();
  }

  Future<void> _verify(AuthController controller) async {
    if (widget.flow == OtpFlow.passwordReset) {
      final String email = widget.email ?? controller.resetEmail;
      final String otp = _pinController.text.trim();
      final bool verified = await controller.verifyResetOtp(email: email, otp: otp);
      if (!verified) return;
      await AppNav.push(ResetScreen(email: email, otp: otp));
      return;
    }

    final bool verified = await controller.verifyEmail(_pinController.text.trim());
    if (!verified) return;
    await AppNav.push(
      const SuccessScreen(
        titleKey: 'account_created',
        messageKey: 'account_created_message',
        destination: LoginScreen(),
        buttonKey: 'get_started',
      ),
    );
  }

  void _startResendTimer() {
    _resendTimer?.cancel();
    _remainingSeconds.value = _resendCooldownSeconds;
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (Timer timer) {
      final int nextValue = _remainingSeconds.value - 1;
      if (nextValue <= 0) {
        _remainingSeconds.value = 0;
        timer.cancel();
        return;
      }
      _remainingSeconds.value = nextValue;
    });
  }

  String _formatDuration(int seconds) {
    final int minutes = seconds ~/ 60;
    final int remainder = seconds % 60;
    return '$minutes:${remainder.toString().padLeft(2, '0')}';
  }
}
