import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pinput/pinput.dart';
import 'package:yap/features/sign_up/view/add_name_screen.dart';
import 'package:yap/theme/theme_extensions.dart';
import 'package:yap/utils/constants.dart';
import 'package:yap/widgets/loading_overlay.dart';

class SignUpVerifyOtpScreen extends StatefulWidget {
  const SignUpVerifyOtpScreen({super.key});

  static const id = 'SignUpVerifyOtpScreen';

  @override
  State<SignUpVerifyOtpScreen> createState() => _SignUpVerifyOtpScreenState();
}

class _SignUpVerifyOtpScreenState extends State<SignUpVerifyOtpScreen> {
  final TextEditingController _otpController = TextEditingController();
  final FocusNode _otpFocusNode = FocusNode();

  bool _otpSent = false;
  bool isOverlayLoading = false;

  Timer? _timer;
  final ValueNotifier<int?> _timeLeftForResentOtpNotifier = ValueNotifier(null);

  @override
  void initState() {
    super.initState();

    _sendOtp();
  }

  @override
  void dispose() {
    _otpController.dispose();
    _otpFocusNode.dispose();
    _timer?.cancel();
    _timeLeftForResentOtpNotifier.dispose();
    super.dispose();
  }

  Future<void> _sendOtp() async {
    setState(() => _otpSent = false);
    await Future.delayed(const Duration(seconds: 2));
    setState(() => _otpSent = true);
    _onCodeSent();
  }

  void _onCodeSent() {
    _otpFocusNode.requestFocus();

    _timer = Timer.periodic(
      const Duration(seconds: 1),
      (timer) {
        if (timer.tick == Constants.otpExpirationDuration.inSeconds) {
          timer.cancel();
          _timer = null;
        }

        _timeLeftForResentOtpNotifier.value =
            Constants.otpExpirationDuration.inSeconds - timer.tick;
      },
    );

    setState(() {});
  }

  Future<void> _verifyOtp() async {
    setState(() => isOverlayLoading = true);
    await Future.delayed(const Duration(seconds: 2));
    setState(() => isOverlayLoading = false);
    _onVerify();
  }

  void _onVerify() {
    Navigator.pushNamedAndRemoveUntil(
      context,
      AddNameScreen.id,
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return LoadingOverlay(
      isLoading: isOverlayLoading,
      child: Scaffold(
        appBar: AppBar(),
        body: ListView(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          children: [
            const SizedBox(height: 108),
            Text(
              _otpSent
                  ? 'enter the code we text you\non +1 0000000000.'
                  : 'hold tight we’re just\nconfirming it’s you',
              textAlign: TextAlign.center,
              style: context.textTheme.headlineMedium?.copyWith(
                color: context.tokens.contentPrimaryColor,
              ),
            ),
            const SizedBox(height: 20),
            Pinput(
              length: 4,
              controller: _otpController,
              focusNode: _otpFocusNode,
              enabled: _otpSent,
              pinAnimationType: PinAnimationType.slide,
              defaultPinTheme: PinTheme(
                height: 80,
                width: 60,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  gradient: LinearGradient(
                    colors: [
                      const Color(0xFFD3D3D3).withOpacity(0.3),
                      const Color(0xFFF0F0F0).withOpacity(0.3),
                      const Color(0xFFE4E4E4).withOpacity(0.3),
                    ],
                  ),
                ),
                textStyle: context.textTheme.displayLarge
                    ?.copyWith(color: context.tokens.staticBlack),
              ),
              submittedPinTheme: PinTheme(
                height: 80,
                width: 60,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFF427DFF),
                      Color(0xFF2F1EF3),
                    ],
                  ),
                ),
                textStyle: context.textTheme.displayLarge
                    ?.copyWith(color: context.tokens.staticWhite),
              ),
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              showCursor: false,
              closeKeyboardWhenCompleted: false,
              onChanged: (v) {
                if (v.length == 4) {
                  _otpFocusNode.unfocus();
                  _verifyOtp();
                }
              },
            ),
          ],
        ),
        bottomNavigationBar: ValueListenableBuilder(
          valueListenable: _timeLeftForResentOtpNotifier,
          builder: (context, value, child) => value == null
              ? const SizedBox.shrink()
              : Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20).copyWith(
                    bottom: MediaQuery.viewInsetsOf(context).bottom + 20,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      value == 0
                          ? Text.rich(
                              TextSpan(
                                text: 'request new code ',
                                children: [
                                  TextSpan(
                                    text: 'resend',
                                    recognizer: TapGestureRecognizer()
                                      ..onTap = _sendOtp,
                                    style: context.textTheme.paragraphMedium
                                        ?.copyWith(
                                      color: context.tokens.contentTagColor,
                                      fontWeight: FontWeight.w600,
                                      decoration: TextDecoration.underline,
                                      decorationColor:
                                          context.tokens.contentTagColor,
                                    ),
                                  ),
                                ],
                              ),
                              style:
                                  context.textTheme.paragraphMedium?.copyWith(
                                color: context.tokens.contentPrimaryColor,
                              ),
                            )
                          : Text.rich(
                              TextSpan(
                                text: 'you can request for new code in',
                                children: [
                                  TextSpan(
                                    text: ' $value ',
                                    style: context.textTheme.paragraphMedium
                                        ?.copyWith(
                                      color: context.tokens.contentPrimaryColor,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const TextSpan(text: 'seconds'),
                                ],
                              ),
                              style:
                                  context.textTheme.paragraphMedium?.copyWith(
                                color: context.tokens.contentPrimaryColor,
                              ),
                            ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}
