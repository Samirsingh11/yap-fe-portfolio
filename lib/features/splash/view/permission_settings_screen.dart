import 'dart:ffi';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:smooth_corner/smooth_corner.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:yap/services/contacts_service.dart';
import 'package:yap/services/location_service.dart';
import 'package:yap/theme/theme_extensions.dart';
import 'package:yap/utils/constants.dart';
import 'package:yap/utils/generics.dart';
import 'package:yap/utils/globals.dart';
import 'package:yap/utils/routeObserver.dart';
import 'package:yap/widgets/custom_button.dart';
import 'package:yap/widgets/custom_inner_shadow.dart';
import 'package:yap/widgets/custom_snack_bar.dart';
import 'package:yap/widgets/image_handler.dart';

class PermissionSettingsScreen extends StatefulWidget {
  const PermissionSettingsScreen(
      {super.key, required this.locationStrict, required this.funcToExec});

  static const id = 'PermissionSettingsScreen';

  final bool locationStrict;
  final Function funcToExec;

  @override
  State<PermissionSettingsScreen> createState() =>
      _PermissionSettingsScreenState();
}

class _PermissionSettingsScreenState extends State<PermissionSettingsScreen>
    with WidgetsBindingObserver {
  String? title;
  bool? contactEnabled;
  bool? locationEnabled;
  String? path;

  final dataMap = {
    Permission.contacts: {
      'title': Constants.permissionSettingsScreenContactTitle,
      'path': 'assets/images/permission_setting_screen_contact.png'
    },
    Permission.locationWhenInUse: {
      'title': Constants.permissionSettingsScreenLocationTitle,
      'path': 'assets/images/permission_setting_screen_location.png'
    }
  };

  permissionHandler(Permission permision) async {
    if (permision == Permission.contacts) {
      contactEnabled = await ContactsService.isContactsPermissionGranted();

      if (contactEnabled != true) {
        final hasContactPermission = await ContactsService.requestPermission();

        if (!hasContactPermission) {
          showErrorSnackBar(
            Constants.contactsRejectMessage,
          );
          Globals.permissionHelperRunning = false;
        }
      }
    } else {
      locationEnabled = await LocationService.hasLocationAccess();
      if (locationEnabled != true) {
        final isGpsEnabled = await LocationService.isGpsEnabled();
        if (!isGpsEnabled) {
          await LocationService.openLocationSettings();
        } else {
          final hasLocationPermission =
              await LocationService.requestPermission();

          if (!hasLocationPermission) {
            Globals.permissionHelperRunning = false;
            showErrorSnackBar(
              Constants.locationRejectMessage,
            );
          }
        }
      }
    }

    await status();
  }

  status() async {
    if (contactEnabled != true) {
      contactEnabled = await ContactsService.isContactsPermissionGranted();
    }
    if (locationEnabled != true && widget.locationStrict == true) {
      locationEnabled = await LocationService.hasLocationAccess();
    }

    if (contactEnabled == true &&
        (widget.locationStrict == true ? locationEnabled : true) == true) {
      if (RouteObserverService.instance.currentRoute ==
          PermissionSettingsScreen.id) {
        Navigator.pop(Globals.getContext() ?? context);
        await Future.delayed(const Duration(milliseconds: 100));

        await widget.funcToExec.call();
      }
    }
    setState(() {});
  }

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      status();
    });

    WidgetsBinding.instance.addObserver(this);

    Globals.mixpannel?.track(
      'permission setting page landed',
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _checkPermissions();
    }
  }

  void _checkPermissions() async {
    await status();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 0,
      ),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: 116.h,
          ),
          CustomImageHandler(
            fontSizeFor: 31,
            imagePath: 'assets/images/permission_settings_screen_a1.png',
            shape: BoxShape.rectangle,
            width: 414.26.w,
            height: 159.6.h,
          ),
          SizedBox(height: 24.h),
          SizedBox(
            width: 298.w,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  Constants.permissionSettingsScreenTitle,
                  style: context.textTheme.headingLarge
                      ?.copyWith(color: context.tokens.contentPrimaryColor),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 16.h),
                Text(
                  Constants.permissionSettingsScreenSubTitle,
                  style: context.textTheme.labelLarge
                      ?.copyWith(color: context.tokens.contentTertiaryColor),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 56.h),
                permissionCard(
                  context,
                  Permission.contacts,
                  iconPath: dataMap[Permission.contacts]!['path']!,
                  title: dataMap[Permission.contacts]!['title']!,
                  value: contactEnabled == true,
                ),
                if (widget.locationStrict == true) ...[
                  SizedBox(height: 16.h),
                  permissionCard(
                    context,
                    Permission.locationWhenInUse,
                    iconPath: dataMap[Permission.locationWhenInUse]!['path']!,
                    title: dataMap[Permission.locationWhenInUse]!['title']!,
                    value: locationEnabled == true,
                  ),
                ]
                // const SizedBox(height: 95.4),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: Padding(
          padding: EdgeInsets.only(bottom: 25.h, left: 20.w, right: 20.w),
          child: Material(
            color: Colors.transparent,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: 'check ',
                        style: context.textTheme.paragraphMedium?.copyWith(
                            color: context.tokens.contentPrimaryColor),
                      ),
                      TextSpan(
                        text: 'privacy policy',
                        recognizer: isNullOrBlank(Constants.privacyPolicyLink)
                            ? null
                            : (TapGestureRecognizer()
                              ..onTap = () {
                                launchUrl(
                                  Uri.parse(Constants.privacyPolicyLink),
                                  mode: Constants.inAppWebView
                                      ? LaunchMode.platformDefault
                                      : LaunchMode.externalApplication,
                                );

                                Globals.mixpannel?.track(
                                    'permission page privacy policy clicked');
                              }),
                        style: context.textTheme.paragraphSmall?.copyWith(
                            color: const Color(0xff404040),
                            decoration: TextDecoration.underline),
                      ),
                      TextSpan(
                        text: ' & ',
                        style: context.textTheme.paragraphSmall
                            ?.copyWith(color: const Color(0xff404040)),
                      ),
                      TextSpan(
                        text: 'TOS',
                        recognizer: isNullOrBlank(Constants.privacyPolicyLink)
                            ? null
                            : (TapGestureRecognizer()
                              ..onTap = () {
                                launchUrl(
                                  Uri.parse(Constants.privacyPolicyLink),
                                  mode: Constants.inAppWebView
                                      ? LaunchMode.platformDefault
                                      : LaunchMode.externalApplication,
                                );
                                Globals.mixpannel
                                    ?.track('permission page TOS clicked');
                              }),
                        style: context.textTheme.paragraphSmall?.copyWith(
                            color: const Color(0xff404040),
                            decoration: TextDecoration.underline),
                      ),
                      TextSpan(
                        text: ' for details',
                        style: context.textTheme.paragraphSmall
                            ?.copyWith(color: const Color(0xff404040)),
                      ),
                    ],
                  ),
                )
              ],
            ),
          )),
    );
  }

  Widget permissionCard(BuildContext context, Permission permission,
      {required String iconPath, required String title, bool value = false}) {
    return GestureDetector(
        onTap: () {
          if (!value) {
            Globals.mixpannel?.track(
                'permission page toggle clicked ${permission?.toString()}');
            permissionHandler(permission);
          }
        },
        child: InnerShadow(
            shape: SmoothRectangleBorder(
                smoothness: 1,
                borderRadius: const BorderRadius.all(Radius.circular(20))),
            topShadow: InnerShadowParams(
                startAlignment: const Alignment(0, -1),
                endAlignment: const Alignment(0, -0.75),
                colors: [
                  const Color(0xff000000).withOpacity(0.07),
                  Colors.transparent,
                  Colors.transparent
                ]),
            child: Container(
              width: 320.w,
              padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 12.w),
              decoration: ShapeDecoration(
                  shape: SmoothRectangleBorder(
                      smoothness: 1,
                      borderRadius:
                          const BorderRadius.all(Radius.circular(20))),
                  color: const Color(0xffF7F7F7)),
              child: Row(
                children: [
                  CustomImageHandler(
                    fontSizeFor: 31,
                    imagePath: iconPath,
                    width: 30.w,
                    height: 30.h,
                  ),
                  SizedBox(
                    width: 12.w,
                  ),
                  Expanded(
                      child: Text(
                    title,
                    style: TextStyle(
                      fontFamily: 'VisbyRoundCF',
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  )),
                  SizedBox(
                    width: 12.w,
                  ),
                  SizedBox(
                    width: 32.w,
                    height: 20.h,
                    child: FittedBox(
                        fit: BoxFit.fill,
                        child: Switch(
                          value: value,
                          onChanged: (data) {
                            if (!value) {
                              permissionHandler(permission);
                              Globals.mixpannel?.track(
                                  'permission page toggle clicked ${permission?.toString()}');
                            }
                          },
                          thumbColor: WidgetStateProperty.resolveWith<Color>(
                              (Set<WidgetState> states) {
                            if (states.contains(WidgetState.disabled)) {
                              return const Color(0xffF7F7F7);
                            }
                            return const Color(0xffF7F7F7);
                          }),
                          trackOutlineColor: WidgetStateProperty.resolveWith(
                            (final Set<WidgetState> states) {
                              if (states.contains(WidgetState.selected)) {
                                return null;
                              }

                              return const Color(0xffD4D4D4);
                            },
                          ),
                          materialTapTargetSize:
                              MaterialTapTargetSize.shrinkWrap,
                          activeTrackColor: const Color(0xff335CFF),
                          inactiveTrackColor: const Color(0xffD4D4D4),
                        )),
                  ),
                ],
              ),
            )));
  }
}
