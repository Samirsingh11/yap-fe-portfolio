import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:share_plus/share_plus.dart';
import 'package:yap/features/auth/bloc/auth_bloc.dart';
import 'package:yap/features/auth/model/user.dart';
import 'package:yap/features/home/add/bloc/users_bloc.dart';
import 'package:yap/features/onboarding/widgets/onboarding_text_field.dart';
import 'package:yap/theme/theme_extensions.dart';
import 'package:yap/utils/generics.dart';
import 'package:yap/widgets/gradient_button.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({
    super.key,
  });

  static const id = 'EditProfileScreen';

  @override
  State<EditProfileScreen> createState() => _EditProfileScreen();
}

class _EditProfileScreen extends State<EditProfileScreen> {
  File? selectedImage;
  User? _user;

  // Future<void> _updateImage(File? file) async {
  //   setState(() => selectedImage = file);
  //   String? path;
  //   if (file != null) {
  //     path = await storeFileInTempDirectory(file);
  //   }
  //   // ignore: use_build_context_synchronously
  //   // final user = AuthBloc.getCurrentUser(context);
  //   final user = BlocProvider.of<AuthBloc>(context).getCurrentUser(context);
  //   (BlocProvider.of<AuthBloc>(context).state as AuthAuthenticated)
  //       .user
  //       .copyWith(profilePic: path);
  // }

  void _init() {
    _user =
        (BlocProvider.of<AuthBloc>(context).state as AuthAuthenticated).user;
  }

  @override
  void initState() {
    _init();
    // WidgetsBinding.instance.addPostFrameCallback((_) {

    // });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthAuthenticated) {
            setState(() {
              _user = state.user;
            });
          }
        },
        child: Scaffold(
          appBar: AppBar(
            toolbarHeight: 52.h,
            leading: Padding(
              padding: EdgeInsets.only(left: 16.w),
              child: IconButton(
                icon: const Icon(Icons.arrow_back),
                iconSize: 24.h,
                onPressed: () {
                  Navigator.of(context).pop();
                },
              ),
            ),
            titleSpacing: 8.w,
            title: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'edit profile',
                  style: context.textTheme.labelXLarge
                      ?.copyWith(color: context.tokens.contentPrimaryColor),
                )),
            actions: [
              Padding(
                  padding: EdgeInsets.only(right: 20.w),
                  child: GradientButton.compactAndRounded(
                    text: 'save',
                    onTap: () {},
                    size: Size(86.w, 36.h),
                  )),
            ],
          ),
          body: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 20.h),
                child: Center(
                  child: CircleAvatar(
                    radius: 76.r,
                    backgroundColor: context.tokens.surfaceSecondaryColor,
                    backgroundImage: selectedImage != null
                        ? FileImage(selectedImage!)
                        : null,
                    child: selectedImage != null
                        ? null
                        : _user!.name == null
                            ? Icon(
                                Icons.add,
                                size: 60,
                                color: context.tokens.contentPrimaryColor,
                              )
                            : Text(
                                getInitials(_user!.name),
                                textAlign: TextAlign.center,
                                style: context.textTheme.kalam?.copyWith(
                                  color: context.tokens.contentPrimaryColor,
                                ),
                              ),
                  ),
                ),
              ),
              editBuilder(context, 'first name', [_user!.firstName])
            ],
          ),
        ));
  }

  Widget editBuilder(
    BuildContext context,
    String title,
    List<dynamic> fields,
  ) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 4.h),
      child: Column(
        children: [
          Text(title,
              style: context.textTheme.labelSmall
                  ?.copyWith(color: context.tokens.contentTertiaryColor)),
          Row(children: [
            ...fields.map((r) => (OnboardingTextField(
                  hintText: r,
                )))
          ])
        ],
      ),
    );
  }
}
