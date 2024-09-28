import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_fgbg/flutter_fgbg.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:yap/features/auth/bloc/auth_bloc.dart';
import 'package:yap/features/auth/model/user.dart';
import 'package:yap/features/onboarding_suggestion/bloc/onboarding_suggestions_bloc.dart';
import 'package:yap/features/onboarding_suggestion/model/onBoarding_user_model.dart';
import 'package:yap/services/contacts_service.dart';
import 'package:yap/theme/theme_extensions.dart';
import 'package:yap/utils/bloc_cache.dart';
import 'package:yap/utils/constants.dart';
import 'package:yap/utils/generics.dart';
import 'package:yap/utils/globals.dart';
import 'package:yap/widgets/custom_button.dart';
import 'package:yap/widgets/custom_loader.dart';
import 'package:yap/widgets/custom_snack_bar.dart';
import 'package:yap/widgets/gradient_button.dart';
import 'package:yap/widgets/image_handler.dart';
import 'package:yap/widgets/loading_overlay.dart';

class GrantContactsPermissionScreen extends StatefulWidget {
  static const id = 'GrantContactsPermissionScreen';

  final void Function(BuildContext, bool isSelected)? onPermissionGrant;

  final String instiName;

  const GrantContactsPermissionScreen({
    super.key,
    this.onPermissionGrant,
    required this.instiName,
  });

  @override
  State<GrantContactsPermissionScreen> createState() =>
      _GrantContactsPermissionScreenState();
}

class _GrantContactsPermissionScreenState
    extends State<GrantContactsPermissionScreen> {
  @override
  void setState(VoidCallback fn) {
    if (mounted) super.setState(fn);
  }

  bool _isSelected = true;

  bool _isLoading = true;
  bool _isHandled = false;

  bool _isOverlayLoading = false;
  bool _isPermissionGranted = false;

  @override
  void initState() {
    (() async {
      _isPermissionGranted =
          await ContactsService.isContactsPermissionGranted();
      if (_isPermissionGranted) {
        _onContactPermissionGranted();
      } else {
        _isLoading = false;
        setState(() {});
      }
    })();

    Globals.mixpannel?.track('contact permission page landed');

    super.initState();
  }

  Future<void> _onContactPermissionGranted() async {
    if (_isHandled) return;
    _isHandled = true;

    if (!_isOverlayLoading) setState(() => _isOverlayLoading = true);

    try {
      if (!mounted) return;
      widget.onPermissionGrant?.call(context, _isSelected);

      await Future.delayed(Constants.screenTransitionDuration * 1.05);
      final authState = BlocCache.getBloc<AuthBloc>().state;

      if (authState is AuthAuthenticated) {
        final User user = authState.user;
        final Map<String, OnBoardingUserResponse>? onBoardingSuggestions =
            await ContactsService.computeDifferenceAndUpdate(
          currentUserId: user.id,
          currentUserPhoneNumber: user.phoneNumber!.number,
        );

        if (onBoardingSuggestions != null) {
          BlocCache.getBloc<OnboardingSuggestionsBloc>()
              .add(OnboardingSuggestionLoaded(data: onBoardingSuggestions));
        }
      } else {
        await ContactsService.readContacts(onLoadPhotos: null);
      }
    } catch (_) {
      _isHandled = false;
    }

    if (_isOverlayLoading) setState(() => _isOverlayLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return FGBGNotifier(
      onEvent: (event) async {
        if (event == FGBGType.foreground) {
          _isPermissionGranted =
              await ContactsService.isContactsPermissionGranted();
          if (_isPermissionGranted) _onContactPermissionGranted();
        }
      },
      child: PopScope(
        canPop: !_isLoading,
        child: LoadingOverlay(
          isLoading: _isOverlayLoading && !_isLoading,
          child: Scaffold(
            appBar: AppBar(
              automaticallyImplyLeading: !_isLoading,
              toolbarHeight: 52.h,
            ),
            extendBodyBehindAppBar: true,
            body: _isLoading
                ? const CustomLoader()
                : Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      // mainAxisAlignment: MainAxisAlignment.center,
                      // crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SizedBox(
                          height: 155.h,
                        ),
                        Image.asset(
                          'assets/images/contact_permission_page_icon.png',
                          height: 92,
                          width: 92,
                        ),
                        const SizedBox(height: 16),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 11.5),
                          child: Text(
                            'classmates found at\n${widget.instiName}',
                            textAlign: TextAlign.center,
                            style: context.textTheme.headlineLarge?.copyWith(
                              color: context.tokens.contentPrimaryColor,
                            ),
                          ),
                        ),
                        const SizedBox(height: 48),
                        CustomButton(
                            width: 320.w,
                            height: 48.h,
                            ontap: () async {
                              setState(() => _isOverlayLoading = true);

                              final hasPermission =
                                  await ContactsService.requestPermission();

                              if (hasPermission) {
                                _onContactPermissionGranted();
                              } else {
                                showErrorSnackBar(
                                  Constants.contactsRejectMessage,
                                );
                              }

                              setState(() => _isOverlayLoading = false);
                            },
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                CustomImageHandler(
                                  imagePath: 'assets/images/contactIcon.png',
                                  height: 20.h,
                                  width: 20.w,
                                  fontSizeFor: 20,
                                ),
                                SizedBox(
                                  width: 8.w,
                                ),
                                Text(
                                  'find my friends',
                                  style: context.textTheme.labelLarge?.copyWith(
                                      color: context.tokens.staticWhite),
                                )
                              ],
                            ))
                        // GradientButton(
                        //   text: 'find my friends',
                        //   prefixIcon: SvgPicture.asset(
                        //     'assets/icons/search.svg',
                        //     color: context.tokens.staticWhite,
                        //     height: 20,
                        //     width: 20,
                        //   ),
                        //   onTap:
                        // ),
                      ],
                    ),
                  ),
            bottomNavigationBar: _isLoading
                ? null
                : Padding(
                    padding: const EdgeInsets.all(20).copyWith(
                      bottom: MediaQuery.viewPaddingOf(context).bottom,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            // Image.asset(
                            //   'assets/images/lock.png',
                            //   height: 28,
                            //   width: 28,
                            // ),
                            Checkbox(
                                value: _isSelected,
                                activeColor: context.tokens.contentPrimaryColor,
                                onChanged: (val) {
                                  setState(() {
                                    _isSelected = val ?? false;
                                  });
                                  Globals.mixpannel?.track(
                                      'contact page invite on your behalf',
                                      properties: {'val': _isSelected});
                                }),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                Constants.contactAccessInviteFromBehalfStr,
                                style:
                                    context.textTheme.paragraphMedium?.copyWith(
                                  color: context.tokens.contentPrimaryColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(
                          height: 20.h,
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Material(
                              color: Colors.transparent,
                              child: Text.rich(
                                TextSpan(
                                  children: [
                                    TextSpan(
                                      text: 'check ',
                                      style: context.textTheme.paragraphMedium
                                          ?.copyWith(
                                              color: context
                                                  .tokens.contentPrimaryColor),
                                    ),
                                    TextSpan(
                                      text: 'privacy policy',
                                      recognizer: isNullOrBlank(
                                              Constants.privacyPolicyLink)
                                          ? null
                                          : (TapGestureRecognizer()
                                            ..onTap = () {
                                              launchUrl(
                                                Uri.parse(Constants
                                                    .privacyPolicyLink),
                                                mode: Constants.inAppWebView
                                                    ? LaunchMode.platformDefault
                                                    : LaunchMode
                                                        .externalApplication,
                                              );
                                              Globals.mixpannel?.track(
                                                  'contact access page privacy policy clicked');
                                            }),
                                      style: context.textTheme.paragraphSmall
                                          ?.copyWith(
                                              color: const Color(0xff404040),
                                              decoration:
                                                  TextDecoration.underline),
                                    ),
                                    TextSpan(
                                      text: ' & ',
                                      style: context.textTheme.paragraphSmall
                                          ?.copyWith(
                                              color: const Color(0xff404040)),
                                    ),
                                    TextSpan(
                                      text: 'TOS',
                                      recognizer: isNullOrBlank(
                                              Constants.privacyPolicyLink)
                                          ? null
                                          : (TapGestureRecognizer()
                                            ..onTap = () {
                                              launchUrl(
                                                Uri.parse(Constants
                                                    .privacyPolicyLink),
                                                mode: Constants.inAppWebView
                                                    ? LaunchMode.platformDefault
                                                    : LaunchMode
                                                        .externalApplication,
                                              );
                                              Globals.mixpannel?.track(
                                                  'contact access page tos clicked');
                                            }),
                                      style: context.textTheme.paragraphSmall
                                          ?.copyWith(
                                              color: const Color(0xff404040),
                                              decoration:
                                                  TextDecoration.underline),
                                    ),
                                    TextSpan(
                                      text: ' for details',
                                      style: context.textTheme.paragraphSmall
                                          ?.copyWith(
                                              color: const Color(0xff404040)),
                                    ),
                                  ],
                                ),
                              ),
                            )
                          ],
                        )
                      ],
                    )),
          ),
        ),
      ),
    );
  }
}
