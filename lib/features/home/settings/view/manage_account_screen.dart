import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:yap/features/auth/auth_repository.dart';
import 'package:yap/features/auth/bloc/auth_bloc.dart';
import 'package:yap/features/home/settings/view/settings_screen.dart';
import 'package:yap/features/home/settings/widgets/blocked_users.dart';
import 'package:yap/features/splash/view/splash_screen.dart';
import 'package:yap/theme/theme_extensions.dart';
import 'package:yap/utils/bloc_cache.dart';
import 'package:yap/utils/constants.dart';
import 'package:yap/utils/custom_buttom_sheet.dart';
import 'package:yap/utils/globals.dart';
import 'package:yap/widgets/custom_button.dart';

Future accountAction(int type, int? reason) async {
  Globals.mixpannel?.track('account delete/deactivate action',
      properties: {'action': type, 'reason': reason});
  if (type == 1) {
    await AuthRepository.instance.deactivateAccount(reason);
  } else if (type == 2) {
    await AuthRepository.instance.deleteAccount(reason);
  }
}

class ManageAccountScreen extends StatelessWidget {
  static const id = 'ManageAccountScreen';

  const ManageAccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    Globals.mixpannel?.track(
      'manage account page landed',
    );
    return Scaffold(
        appBar: AppBar(
          toolbarHeight: 52.h,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            iconSize: 24.h,
            onPressed: () {
              Navigator.of(context).pop();
            },
          ),
          title: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'manage account',
              style: context.textTheme.labelXLarge
                  ?.copyWith(color: context.tokens.contentPrimaryColor),
            ),
          ),
          titleSpacing: 4.w,
        ),
        body: Padding(
          padding: EdgeInsets.symmetric(horizontal: 0.w, vertical: 8.h),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              dividerWithTitle(context, 'people', topTile: false),
              buildSettingTile(context, text: 'blocked users', onTap: () {
                Navigator.pushNamed(context, BlockedUsersListView.id);
              }, iconPath: 'assets/icons/how_it_works.svg'),
              // GradientButton.compactAndRounded(
              //   text: 'deactivate account',
              //   onTap: () async {
              //     await accountAction(1);
              //     BlocCache.getBloc<AuthBloc>().add(AuthLogout());
              //     Navigator.pushReplacementNamed(context, AuthScreen.id);
              //   },
              //   applyGradient: false,
              //   textColor: context.tokens.contentPrimaryColor,
              //   size: Size(320.h, 48.w),
              //   defRadius: 8,
              // ),
              dividerWithTitle(context, null, topTile: true),
              CustomButton(
                  width: 320.h,
                  height: 48.h,
                  ontap: () async {
                    if (Constants.showDeleteAccButtomSheetModal) {
                      deactivateAccountPopUp(context);
                    } else {
                      await accountAction(1, null);
                      Navigator.pop(Globals.getContext() ?? context);
                      BlocCache.getBloc<AuthBloc>().add(AuthLogout());
                    }
                  },
                  useGradient: false,
                  solidColor: context.tokens.surfaceSecondaryColor,
                  borderColor: context.tokens.surfaceSecondaryColor,
                  child: Text(
                    'deactivate account',
                    style: context.textTheme.labelLarge
                        ?.copyWith(color: context.tokens.contentPrimaryColor),
                  )),
              SizedBox(
                height: 8.h,
              ),
              CustomButton(
                  width: 320.h,
                  height: 48.h,
                  ontap: () async {
                    if (Constants.showDeleteAccButtomSheetModal) {
                      buildDeleteAccList(context);
                    } else {
                      await accountAction(2, null);
                      Navigator.pop(Globals.getContext() ?? context);
                      BlocCache.getBloc<AuthBloc>().add(AuthLogout());
                    }

                    // await accountAction(2);
                    // BlocCache.getBloc<AuthBloc>().add(AuthLogout());
                    // Navigator.pushReplacementNamed(context, SplashScreen.id,
                    //     arguments: {'hardLogout': true});
                  },
                  useGradient: false,
                  solidColor: Color(0xffDC2626),
                  borderColor: Color(0xffDC2626),
                  child: Text(
                    'delete account',
                    style: context.textTheme.labelLarge
                        ?.copyWith(color: context.tokens.staticWhite),
                  )),
            ],
          ),
        ));
  }
}

void deactivateAccountPopUp(BuildContext context) {
  Globals.mixpannel?.track(
    'deactivate account popup',
  );
  deleteDeactivateAccountBottomSheet(
      context,
      'deactivate account?',
      'your friends will not be able to see your account. you can reactivate your account by logging in again.',
      [
        ButtonConfig(
            title: 'deactivate account',
            onTap: () async {
              await accountAction(1, null);
              Navigator.pop(Globals.getContext() ?? context);
              BlocCache.getBloc<AuthBloc>().add(AuthLogout());
              // Navigator.pushReplacementNamed(
              //     Globals.getContext() ?? context, SplashScreen.id,
              //     arguments: {'hardLogout': true});
            },
            backgroundColor: const Color(0xffDC2626),
            useDangerShadow: true,
            textStyle: context.textTheme.labelLarge
                ?.copyWith(color: context.tokens.staticWhite)),
        ButtonConfig(
            title: 'not now',
            onTap: () async {
              Globals.mixpannel?.track(
                'deactivate account popup not now clicked',
              );
              Navigator.pop(Globals.getContext() ?? context);
            },
            backgroundColor: context.tokens.surfaceSecondaryColor,
            textStyle: context.textTheme.labelLarge
                ?.copyWith(color: context.tokens.contentPrimaryColor))
      ]);
}

final Map<int, String> deleteAccDict = {
  1: 'safety or privacy concerns',
  2: 'i want a fresh start',
  3: 'i don’t use YAP anymore',
  4: 'i don’t know how to use it',
  5: 'other reason',
};

buildDeleteAccList(BuildContext context) {
  Globals.mixpannel?.track(
    'delete acc list popup',
  );
  CustomBottomSheet.show(
    context: context,
    builder: (context) {
      return SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Text(
                'delete your account?',
                style: context.textTheme.headingXSmall
                    ?.copyWith(color: context.tokens.contentPrimaryColor),
              ),
              SizedBox(height: 12.h),
              Text(
                'all account information will be deleted, this cannot be undone or recovered',
                textAlign: TextAlign.center,
                style: context.textTheme.labelMedium
                    ?.copyWith(color: const Color(0xff717171)),
              ),
              SizedBox(height: 20.h),
              ...deleteAccDict.entries
                  .map((entry) => Column(
                        children: [
                          GestureDetector(
                            onTap: () {
                              Globals.mixpannel?.track(
                                  'delete acc list selected reason popup',
                                  properties: {'reason': entry.key});
                              Navigator.pop(Globals.getContext() ?? context);
                              deleteAccFirstPopUp(
                                  Globals.getContext() ?? context, entry.key);

                              // reportFinalBuilder(context, user, entry.key);
                            },
                            child: Padding(
                              padding: EdgeInsets.symmetric(vertical: 12.h),
                              child: Text(
                                entry.value,
                                style:
                                    context.textTheme.paragraphLarge?.copyWith(
                                  color: context.tokens.contentPrimaryColor,
                                ),
                              ),
                            ),
                          ),
                          if (entry.key != deleteAccDict.length)
                            const Divider(),
                        ],
                      ))
                  .toList(),
            ],
          ),
        ),
      );
    },
  );
}

void deleteAccFirstPopUp(BuildContext context, int reason) {
  Globals.mixpannel
      ?.track('delete acc first popup', properties: {'reason': reason});
  deleteDeactivateAccountBottomSheet(
      context, 'are you sure?', 'you can deactivate your account instead', [
    ButtonConfig(
        title: 'deactivate account',
        onTap: () async {
          Navigator.pop(Globals.getContext() ?? context);
          deactivateAccountPopUp(Globals.getContext() ?? context);
        },
        backgroundColor: const Color(0xffDC2626),
        useDangerShadow: true,
        textStyle: context.textTheme.labelLarge
            ?.copyWith(color: context.tokens.staticWhite)),
    ButtonConfig(
        title: 'proceed with deletion',
        onTap: () async {
          Navigator.pop(Globals.getContext() ?? context);
          deleteAccFinalPopUp(Globals.getContext() ?? context, reason);
        },
        backgroundColor: context.tokens.surfaceSecondaryColor,
        textStyle: context.textTheme.labelLarge
            ?.copyWith(color: context.tokens.contentPrimaryColor))
  ]);
}

void deleteAccFinalPopUp(BuildContext context, int reason) {
  Globals.mixpannel
      ?.track('delete acc final popup', properties: {'reason': reason});
  deleteDeactivateAccountBottomSheet(
      context,
      'are you sure you want to delete your account?',
      'your friends will not be able to see your account. you can reactivate your account by logging in again.',
      [
        ButtonConfig(
            title: 'proceed with deletion',
            onTap: () async {
              await accountAction(2, reason);
              Navigator.pop(Globals.getContext() ?? context);
              BlocCache.getBloc<AuthBloc>().add(AuthLogout());
              // Navigator.pushReplacementNamed(
              //     Globals.getContext() ?? context, SplashScreen.id,
              //     arguments: {'hardLogout': true});
            },
            backgroundColor: const Color(0xffDC2626),
            useDangerShadow: true,
            textStyle: context.textTheme.labelLarge
                ?.copyWith(color: context.tokens.staticWhite)),
        ButtonConfig(
            title: 'not now',
            onTap: () async {
              Globals.mixpannel?.track('delete acc final popup not now clicked',
                  properties: {'reason': reason});
              Navigator.pop(Globals.getContext() ?? context);
            },
            backgroundColor: context.tokens.surfaceSecondaryColor,
            textStyle: context.textTheme.labelLarge
                ?.copyWith(color: context.tokens.contentPrimaryColor))
      ]);
}

class ButtonConfig {
  final String title;
  final VoidCallback onTap;
  final Color? backgroundColor;
  final TextStyle? textStyle;
  final bool? useDangerShadow;

  ButtonConfig({
    required this.title,
    required this.onTap,
    this.backgroundColor,
    this.useDangerShadow,
    this.textStyle,
  });
}

void deleteDeactivateAccountBottomSheet(
  BuildContext context,
  String title,
  String subtitle,
  List<ButtonConfig> btns,
) {
  CustomBottomSheet.show(
    context: context,
    builder: (context) {
      return SizedBox(
        // height: 266.h,
        // width: 360.w,
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 20.w),
              child: Column(
                children: [
                  Text(
                    title,
                    style: context.textTheme.headingSmall
                        ?.copyWith(color: context.tokens.contentPrimaryColor),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    subtitle,
                    style: context.textTheme.labelMedium
                        ?.copyWith(color: Color(0xff717171)),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(vertical: 16.h, horizontal: 20.w),
              child: Column(
                children: btns.map((btn) {
                  return Padding(
                    padding: EdgeInsets.only(bottom: 8.h),
                    child: CustomButton(
                      width: 320.w,
                      height: 48.h,
                      ontap: btn.onTap,
                      solidColor: btn.backgroundColor ??
                          context.tokens.contentDangerColor,
                      useGradient: btn.useDangerShadow,
                      gradient: btn.useDangerShadow == true
                          ? const LinearGradient(
                              begin: Alignment(0.00, -1.00),
                              end: Alignment(0, 1),
                              colors: [Color(0xffDC2626), Color(0xffDC2626)],
                            )
                          : null,
                      borderColor: btn.useDangerShadow == true
                          ? const Color(0xffC21212)
                          : null,
                      child: Text(
                        btn.title,
                        style: btn.textStyle ??
                            context.textTheme.labelLarge
                                ?.copyWith(color: Colors.white),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      );
    },
  );
}
