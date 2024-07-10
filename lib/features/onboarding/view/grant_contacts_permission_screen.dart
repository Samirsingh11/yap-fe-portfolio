import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_fgbg/flutter_fgbg.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:yap/features/auth/bloc/auth_bloc.dart';
import 'package:yap/features/auth/model/user.dart';
import 'package:yap/features/onboarding/services/onboarding_contacts_service.dart';
import 'package:yap/features/onboarding_suggestion/bloc/onboarding_suggestions_bloc.dart';
import 'package:yap/features/onboarding_suggestion/model/onBoarding_user_model.dart';
import 'package:yap/services/contacts_service.dart';
import 'package:yap/theme/theme_extensions.dart';
import 'package:yap/utils/constants.dart';
import 'package:yap/widgets/custom_loader.dart';
import 'package:yap/widgets/custom_snack_bar.dart';
import 'package:yap/widgets/gradient_button.dart';
import 'package:yap/widgets/loading_overlay.dart';

class GrantContactsPermissionScreen extends StatefulWidget {
  static const id = 'GrantContactsPermissionScreen';

  final void Function(BuildContext)? onPermissionGrant;

  const GrantContactsPermissionScreen({
    super.key,
    this.onPermissionGrant,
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

    super.initState();
  }

  Future<void> _onContactPermissionGranted() async {
    if (_isHandled) return;
    _isHandled = true;

    if (!_isOverlayLoading) setState(() => _isOverlayLoading = true);

    try {
      if (!mounted) return;
      widget.onPermissionGrant?.call(context);

      await Future.delayed(Constants.screenTransitionDuration * 1.05);
      final authState = BlocProvider.of<AuthBloc>(context).state;

      if (authState is AuthAuthenticated) {
        final User user = authState.user;
        final Map<String, OnBoardingUserResponse>? onBoardingSuggestions =
            await ContactsService.computeDifferenceAndUpdate(
          currentUserId: user.id,
          currentUserPhoneNumber: user.phoneNumber!.number,
        );

        if (onBoardingSuggestions != null) {
          BlocProvider.of<OnboardingSuggestionsBloc>(context)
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
            ),
            extendBodyBehindAppBar: true,
            body: _isLoading
                ? const CustomLoader()
                : Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Image.asset(
                          'assets/images/location.png',
                          height: 120,
                          width: 120,
                        ),
                        const SizedBox(height: 16),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 11.5),
                          child: Text(
                            'classmates found at\nAbraxas Continuation High School',
                            textAlign: TextAlign.center,
                            style: context.textTheme.headlineLarge?.copyWith(
                              color: context.tokens.contentPrimaryColor,
                            ),
                          ),
                        ),
                        const SizedBox(height: 48),
                        GradientButton(
                          text: 'find my friends',
                          prefixIcon: SvgPicture.asset(
                            'assets/icons/search.svg',
                            color: context.tokens.staticWhite,
                            height: 20,
                            width: 20,
                          ),
                          onTap: () async {
                            setState(() => _isOverlayLoading = true);

                            final hasPermission =
                                await ContactsService.requestPermission();

                            if (hasPermission) {
                              _onContactPermissionGranted();
                            } else {
                              // TODO: update contacts permission message
                              showErrorSnackBar(
                                'The app only works with access to contacts!',
                              );
                            }

                            setState(() => _isOverlayLoading = false);
                          },
                        ),
                      ],
                    ),
                  ),
            bottomNavigationBar: _isLoading
                ? null
                : Padding(
                    padding: const EdgeInsets.all(20).copyWith(
                      bottom: MediaQuery.viewPaddingOf(context).bottom,
                    ),
                    child: Row(
                      children: [
                        Image.asset(
                          'assets/images/lock.png',
                          height: 28,
                          width: 28,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'we care intensely about your privacy.\nlocation is only used to find nearby schools.',
                            style: context.textTheme.paragraphMedium?.copyWith(
                              color: context.tokens.contentPrimaryColor,
                            ),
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
