import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:pinput/pinput.dart';
import 'package:yap/features/auth/auth_repository.dart';
import 'package:yap/features/auth/bloc/auth_bloc.dart';
import 'package:yap/features/auth/enum/otp_verify.dart';
import 'package:yap/features/onboarding/bloc/onboarding_bloc.dart';
import 'package:yap/features/onboarding_suggestion/bloc/onboarding_suggestions_bloc.dart';
import 'package:yap/features/onboarding_suggestion/model/onBoarding_user_model.dart';
import 'package:yap/features/sign_up/sign_up_repository.dart';
import 'package:yap/services/constants_service.dart';
import 'package:yap/services/contacts_service.dart';
import 'package:yap/services/encryption_service.dart';
import 'package:yap/services/hive_storage.dart';
import 'package:yap/theme/theme_extensions.dart';
import 'package:yap/utils/bloc_cache.dart';
import 'package:yap/utils/constants.dart';
import 'package:yap/utils/generics.dart';
import 'package:yap/utils/globals.dart';
import 'package:yap/widgets/loading_overlay.dart';

class SignUpVerifyOtpScreen extends StatefulWidget {
  const SignUpVerifyOtpScreen(
      {super.key, required this.phoneNumber, required this.type, this.concent});

  final String phoneNumber;

  final bool? concent;

  final OtpType type;

  static const id = 'SignUpVerifyOtpScreen';

  @override
  State<SignUpVerifyOtpScreen> createState() => _SignUpVerifyOtpScreenState();
}

class _SignUpVerifyOtpScreenState extends State<SignUpVerifyOtpScreen> {
  final TextEditingController _otpController = TextEditingController();
  final FocusNode _otpFocusNode = FocusNode();

  bool _otpSent = false;
  bool isOverlayLoading = false;
  bool _alreadyPushed = false;

  Timer? _timer;
  final ValueNotifier<int?> _timeLeftForResentOtpNotifier = ValueNotifier(null);

  @override
  void initState() {
    super.initState();

    BlocProvider.of<OnboardingSuggestionsBloc>(
      context,
      listen: false,
    ).add(OnboardingSuggestionInitialize());

    _sendOtp();

    Globals.mixpannel?.track('send otp screen landed', properties: {
      'type': widget.type.toString(),
      'concent': widget.concent,
    });
  }

  @override
  void dispose() {
    _otpController.dispose();
    _otpFocusNode.dispose();
    _timer?.cancel();
    _timeLeftForResentOtpNotifier.dispose();
    super.dispose();
  }

  Future<void> _sendOtp({bool resend = false}) async {
    if (resend == true) {
      Globals.mixpannel?.track(
        'resent otp',
      );
    }
    if (resend) isOverlayLoading = true;
    setState(() => _otpSent = false);

    try {
      await SignUpRepository.instance.sendOtp(
        type: widget.type,
        phoneNumber: widget.phoneNumber,
      );
    } catch (_) {
      if (resend) isOverlayLoading = false;
      setState(() => _otpSent = true);
      return;
    }

    if (resend) isOverlayLoading = false;
    setState(() => _otpSent = true);

    _onCodeSent();
  }

  void _onCodeSent() {
    WidgetsBinding.instance
        .addPostFrameCallback((_) => _otpFocusNode.requestFocus());

    _timeLeftForResentOtpNotifier.value =
        Constants.otpExpirationDuration.inSeconds;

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

    try {
      dynamic meta = BlocProvider.of<OnboardingBloc>(context).getUserMeta();
      meta ??= {};
      meta['can_invite_from_yap_on_usr_initiation_concent'] = widget.concent;
      meta['has_given_contact_access'] = true;
      meta['has_given_location_access'] = true;
      final user = await SignUpRepository.instance.verifyOtp(
        type: widget.type,
        otp: _otpController.text,
        phoneNumber: widget.phoneNumber,
        meta: meta,
      );
      Map<String, OnBoardingUserResponse>? suggestions;

      if (await ContactsService.isContactsPermissionGranted()) {
        if (widget.type == OtpType.SIGNUP) {
          suggestions = await ContactsService.computeDifferenceAndUpdate(
              currentUserId: user.id,
              currentUserPhoneNumber: user.phoneNumber!.number,
              forceUpdateOverride: true);
        } else {
          ContactsService.computeDifferenceAndUpdate(
              currentUserId: user.id,
              currentUserPhoneNumber: user.phoneNumber!.number,
              forceUpdateOverride: true);
        }
      }

      if (Constants.trackFacebookLoginSignupEvents) {
        Globals.facebookAppEventsClient?.logEvent(
          name: '${widget.type.toString()}_event',
        );
      }

      if (mounted) {
        if (suggestions != null) {
          BlocProvider.of<OnboardingSuggestionsBloc>(context)
              .add(OnboardingSuggestionLoaded(data: suggestions));
        }

        HiveStorage.remove('onBoardingData');
        BlocCache.getBloc<AuthBloc>().add(AuthSetUser(user));
        setState(() => isOverlayLoading = false);
      }
    } catch (error) {
      _otpController.clear();
      setState(() => isOverlayLoading = false);
      return;
    }
  }

  void _onVerify() {}

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) async {
        if (state is AuthAuthenticated) {
          if (_alreadyPushed != true) {
            // await AESEncryptor.instance.refetchKeys();
            _onVerify();
            final destination = validateUserAccess(context);
            Navigator.pushNamedAndRemoveUntil(
                context, destination, (_) => false,
                arguments: {'toLoadIntermidiateData': true});
            _alreadyPushed = true;
          }
        }
      },
      child: LoadingOverlay(
        isLoading: isOverlayLoading,
        child: Scaffold(
          appBar: AppBar(
            toolbarHeight: 52.h,
          ),
          body: ListView(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 20),
            children: [
              const SizedBox(height: 108),
              Text(
                _otpSent
                    ? 'enter the code we text you\non +1 ${widget.phoneNumber}.'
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
                      begin: Alignment(0, -1),
                      end: Alignment(0, 1),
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
                    padding:
                        const EdgeInsets.symmetric(horizontal: 20).copyWith(
                      bottom: MediaQuery.viewInsetsOf(context).bottom + 20,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        value <= 0
                            ? Text.rich(
                                TextSpan(
                                  text: 'request new code ',
                                  children: [
                                    TextSpan(
                                      text: 'resend',
                                      recognizer: TapGestureRecognizer()
                                        ..onTap = () => _sendOtp(resend: true),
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
                                        color:
                                            context.tokens.contentPrimaryColor,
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
      ),
    );
  }
}
