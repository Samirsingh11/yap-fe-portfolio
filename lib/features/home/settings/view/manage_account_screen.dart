import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:yap/features/auth/auth_repository.dart';
import 'package:yap/features/auth/bloc/auth_bloc.dart';
import 'package:yap/features/auth/view/auth_screen.dart';
import 'package:yap/features/splash/view/splash_screen.dart';
import 'package:yap/theme/theme_extensions.dart';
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
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
          child: Column(
            children: [
              GradientButton.compactAndRounded(
                text: 'deactivate account',
                onTap: () async {
                  await accountAction(1);
                  BlocProvider.of<AuthBloc>(context).add(AuthLogout());
                  Navigator.pushReplacementNamed(context, AuthScreen.id);
                },
                applyGradient: false,
                textColor: context.tokens.contentPrimaryColor,
                size: Size(320.h, 48.w),
                defRadius: 8,
              ),
              SizedBox(
                height: 8.h,
              ),
              ElevatedButton(
                onPressed: () async {
                  await accountAction(2);
                  BlocProvider.of<AuthBloc>(context).add(AuthLogout());
                  Navigator.pushReplacementNamed(context, AuthScreen.id);
                },
                style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.zero, // Remove internal padding
                  backgroundColor: const Color(0xFFDC2626),
                  shape: RoundedRectangleBorder(
                    side: const BorderSide(
                      width: 1,
                      color: Color(0xFFC21212),
                    ),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  fixedSize: Size(320.w, 48.h), // Set the width and height here
                ),
                child: Center(
                  child: Text(
                    'delete account',
                    style: context.textTheme.labelLarge?.copyWith(
                      color: context.tokens.staticWhite,
                    ),
                  ),
                ),
              )
            ],
          ),
        ));
  }
}
