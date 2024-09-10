import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:smooth_corner/smooth_corner.dart';
import 'package:yap/services/contacts_service.dart';
import 'package:yap/services/location_service.dart';
import 'package:yap/theme/theme_extensions.dart';
import 'package:yap/utils/constants.dart';
import 'package:yap/utils/generics.dart';
import 'package:yap/widgets/custom_button.dart';
import 'package:yap/widgets/custom_inner_shadow.dart';
import 'package:yap/widgets/image_handler.dart';

class PermissionSettingsScreen extends StatefulWidget {
  const PermissionSettingsScreen({super.key, required this.forPermission});

  static const id = 'PermissionSettingsScreen';

  // bool contactAccess;
  // bool locationAccess;

  final Permission forPermission;

  @override
  State<PermissionSettingsScreen> createState() =>
      _PermissionSettingsScreenState();
}

class _PermissionSettingsScreenState extends State<PermissionSettingsScreen>
    with WidgetsBindingObserver {
  String? title;
  bool? enabled;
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

  status() async {
    if (widget.forPermission == Permission.contacts) {
      enabled = !(await ContactsService.getInstance()
          .isContactsPermissionPermanentlyDenined());
    } else {
      enabled = !(await LocationService.hasPermanentlyDeniedLocation());
    }
  }

  @override
  void initState() {
    super.initState();
    title = dataMap[widget.forPermission]?['title'];
    path = dataMap[widget.forPermission]?['path'];

    status();

    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _checkPermissions();
  }

  void _checkPermissions() async {
    status();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 0,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            CustomImageHandler(
              fontSizeFor: 31,
              imagePath: 'assets/images/permission_settings_screen_a1.png',
              shape: BoxShape.rectangle,
              width: 414.26.w,
              height: 159.6.h,
            ),
            SizedBox(height: 24.h),
            Container(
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
                    iconPath: path!,
                    title: title!,
                    value: enabled == true,
                  ),
                  // SizedBox(height: 16.h),
                  SizedBox(height: 95.4),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Padding(
          padding: EdgeInsets.only(bottom: 25.h, left: 25.w, right: 25.w),
          child: CustomButton(
            height: 48.h,
            width: 320.w,
            ontap: () async {
              await openAppSettings();
              await allPermissionHandler(context);
            },
            child: Text(
              Constants.permissionSettingsScreenBtnText,
              style: context.textTheme.labelLarge
                  ?.copyWith(color: context.tokens.staticWhite),
            ),
          )),
    );
  }

  Widget permissionCard(BuildContext context,
      {required String iconPath, required String title, bool value = false}) {
    return InnerShadow(
        shape: SmoothRectangleBorder(
            smoothness: 1, borderRadius: BorderRadius.all(Radius.circular(20))),
        topShadow: InnerShadowParams(
            startAlignment: Alignment(0, -1),
            endAlignment: Alignment(0, -0.75),
            colors: [
              Color(0xff000000).withOpacity(0.07),
              Colors.transparent,
              Colors.transparent
            ]),
        child: Container(
          width: 320.w,
          padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 12.w),
          decoration: ShapeDecoration(
              shape: SmoothRectangleBorder(
                  smoothness: 1,
                  borderRadius: BorderRadius.all(Radius.circular(20))),
              color: Color(0xffF7F7F7)),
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
                      onChanged: (data) {},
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
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      activeTrackColor: Color(0xff335CFF),
                      inactiveTrackColor: const Color(0xffD4D4D4),
                    )),
              ),
            ],
          ),
        ));
  }
}
