import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:yap/features/auth/auth_repository.dart';
import 'package:yap/features/auth/bloc/auth_bloc.dart';
import 'package:yap/features/auth/view/auth_screen.dart';
import 'package:yap/features/home/settings/view/settings_screen.dart';
import 'package:yap/features/home/settings/widgets/blocked_users.dart';
import 'package:yap/features/splash/view/splash_screen.dart';
import 'package:yap/theme/theme_extensions.dart';
import 'package:yap/widgets/custom_button.dart';
import 'package:yap/widgets/gradient_button.dart';

class ManageAccountScreen extends StatelessWidget {
  static const id = 'ManageAccountScreen';

  const ManageAccountScreen({super.key});

  Future accountAction(int type) async {
    if (type == 1) {
      await AuthRepository.instance.deactivateAccount();
    } else if (type == 2) {
      await AuthRepository.instance.deleteAccount();
    }
  }

  @override
  Widget build(BuildContext context) {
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
              //     BlocProvider.of<AuthBloc>(context).add(AuthLogout());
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
                    await accountAction(1);
                    BlocProvider.of<AuthBloc>(context).add(AuthLogout());
                    Navigator.pushReplacementNamed(context, SplashScreen.id,
                        arguments: {'hardLogout': true});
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
                    await accountAction(2);
                    BlocProvider.of<AuthBloc>(context).add(AuthLogout());
                    Navigator.pushReplacementNamed(context, SplashScreen.id,
                        arguments: {'hardLogout': true});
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
