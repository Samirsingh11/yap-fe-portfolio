import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_fgbg/flutter_fgbg.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart'
    as PermissionHandler;
import 'package:url_launcher/url_launcher.dart';
import 'package:yap/features/auth/auth_repository.dart';
import 'package:yap/services/location_service.dart';
import 'package:yap/theme/theme_extensions.dart';
import 'package:yap/utils/constants.dart';
import 'package:yap/utils/generics.dart';
import 'package:yap/utils/globals.dart';
import 'package:yap/widgets/custom_button.dart';
import 'package:yap/widgets/custom_loader.dart';
import 'package:yap/widgets/custom_snack_bar.dart';
import 'package:yap/widgets/gradient_button.dart';
import 'package:yap/widgets/loading_overlay.dart';

class GrantLocationPermissionScreen extends StatefulWidget {
  static const id = 'GrantLocationPermissionScreen';

  final void Function(BuildContext, double, double)? onPermissionGrant;
  final bool canPop;

  static bool get isOpen => _isOpen;
  static bool _isOpen = false;

  const GrantLocationPermissionScreen({
    super.key,
    this.onPermissionGrant,
    this.canPop = true,
  });

  @override
  State<GrantLocationPermissionScreen> createState() =>
      _GrantLocationPermissionScreenState();
}

class _GrantLocationPermissionScreenState
    extends State<GrantLocationPermissionScreen> {
  @override
  void setState(VoidCallback fn) {
    if (mounted) super.setState(fn);
  }

  bool _isLoading = true;
  bool _isHandled = false;

  bool _isOverlayLoading = false;

  bool _isGpsEnabled = false;
  bool _isPermissionGranted = false;

  StreamSubscription<ServiceStatus>? _serviceSubscription;

  @override
  void initState() {
    GrantLocationPermissionScreen._isOpen = true;

    final serviceStream = Geolocator.getServiceStatusStream();
    _serviceSubscription = serviceStream.listen((status) async {
      if (!_isGpsEnabled && status == ServiceStatus.enabled) {
        _isPermissionGranted = await LocationService.hasLocationAccess();
        setState(() {});

        if (_isPermissionGranted) _onGrantAccess();
      }
    });

    (() async {
      _isGpsEnabled = await LocationService.isGpsEnabled();
      _isPermissionGranted = await LocationService.hasLocationAccess();

      if (_isGpsEnabled && _isPermissionGranted) {
        _onGrantAccess();
      } else {
        _isLoading = false;
        setState(() {});
      }
    })();

    Globals.mixpannel?.track('location permission page landed');

    super.initState();
  }

  Future<void> _onGrantAccess() async {
    if (_isHandled) return;

    _isHandled = true;

    if (!_isOverlayLoading) setState(() => _isOverlayLoading = true);

    try {
      final handledPermission = await handlePermission(
          PermissionHandler.Permission.notification,
          openAppSettingsIfRequired: false);

      if (handledPermission) {
        final token = await initializeFcmToken();
        await AuthRepository.instance.updateFcmToken(fcmToken: token);
      }

      await LocationService.updateCurrentLocation(
        updateLocation: (location) => widget.onPermissionGrant
            ?.call(context, location.latitude, location.longitude),
      );

      if (!mounted) return;
    } catch (_) {
      _isHandled = false;
    }

    if (_isOverlayLoading) setState(() => _isOverlayLoading = false);
  }

  @override
  void dispose() {
    GrantLocationPermissionScreen._isOpen = false;

    _serviceSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FGBGNotifier(
      onEvent: (event) async {
        if (event == FGBGType.foreground) {
          _isGpsEnabled = await LocationService.isGpsEnabled();
          _isPermissionGranted = await LocationService.hasLocationAccess();

          if (_isGpsEnabled && _isPermissionGranted) {
            _onGrantAccess();
          } else {
            setState(() {});
          }
        }
      },
      child: PopScope(
        canPop: widget.canPop && !_isLoading,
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
                          'assets/images/location.png',
                          height: 120,
                          width: 120,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'connect your school to\nfind your friends',
                          textAlign: TextAlign.center,
                          style: context.textTheme.headlineLarge?.copyWith(
                            color: context.tokens.contentPrimaryColor,
                          ),
                        ),
                        const SizedBox(height: 48),
                        CustomButton(
                            height: 48.h,
                            width: 320.w,
                            ontap: () async {
                              setState(() => _isOverlayLoading = true);

                              if (!_isGpsEnabled) {
                                await LocationService.openLocationSettings();
                                setState(() => _isOverlayLoading = false);
                                return;
                              }

                              final hasPermission =
                                  await LocationService.requestPermission(
                                      locationStrict: true);

                              if (hasPermission) {
                                await _onGrantAccess();
                              } else {
                                showErrorSnackBar(
                                  Constants.locationRejectMessage,
                                );
                              }

                              setState(() => _isOverlayLoading = false);
                            },
                            child: Text('continue',
                                style: context.textTheme.labelLarge?.copyWith(
                                    color: context.tokens.staticWhite)))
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
                            Image.asset(
                              'assets/images/lock.png',
                              height: 28,
                              width: 28,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'your privacy is our top priority. location is only used to find nearby schools.',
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
                                                  'location access page privacy policy clicked');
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
                                                  'location access page tos clicked');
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
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
