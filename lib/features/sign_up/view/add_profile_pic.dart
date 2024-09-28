import 'dart:io' show File;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:yap/features/auth/bloc/auth_bloc.dart';
import 'package:yap/features/onboarding_suggestion/views/onboarding_suggestions_screen.dart';
import 'package:yap/features/sign_up/bloc/sign_up_bloc.dart';
import 'package:yap/features/sign_up/enum/gender.dart';
import 'package:yap/features/sign_up/sign_up_repository.dart';
import 'package:yap/theme/theme_extensions.dart';
import 'package:yap/utils/bloc_cache.dart';
import 'package:yap/utils/custom_bloc_observer.dart';
import 'package:yap/utils/generics.dart';
import 'package:yap/utils/globals.dart';
import 'package:yap/widgets/custom_button.dart';
import 'package:yap/widgets/gradient_button.dart';
import 'package:yap/widgets/image_handler.dart';
import 'package:yap/widgets/loading_overlay.dart';

class AddProfilePic extends StatefulWidget {
  const AddProfilePic({super.key});

  static const id = 'AddProfilePic';

  @override
  State<AddProfilePic> createState() => _AddProfilePicState();
}

class _AddProfilePicState extends State<AddProfilePic> {
  @override
  void setState(VoidCallback fn) {
    if (mounted) super.setState(fn);
  }

  bool isOverlayLoading = false;
  File? selectedImage;

  @override
  void initState() {
    super.initState();
    _init();
    Globals.mixpannel?.track(
      'add profile pic page landed',
    );
  }

  void _init() {
    try {
      final meta = BlocProvider.of<SignUpBloc>(context).getUserMeta();
      if (meta?['profile_pic'] != null) {
        selectedImage = File(meta?['profile_pic']);
      }
    } catch (_) {}
  }

  Future<void> _updateImage(File? file) async {
    setState(() => selectedImage = file);
    if (file != null) {
      Globals.mixpannel?.track(
        'profile pic uploaded onboarding',
      );
      await storeFileInTempDirectory(file);
    }
    // // ignore: use_build_context_synchronously
    // // final user = AuthBloc.getCurrentUser(context);
    // final user = BlocCache.getBloc<AuthBloc>().getCurrentUser(context);

    // // ignore: use_build_context_synchronously
    // if (user != null) {
    //   // BlocProvider.of<SignUpBloc>(context).add(
    //   //   SignUpAddProfilePic(user.id, profilePic: path),
    //   // );
    // }
  }

  Future<void> _updateDetails({bool includeProfilePic = true}) async {
    setState(() => isOverlayLoading = true);

    try {
      final meta = BlocProvider.of<SignUpBloc>(context).getUserMeta()!;

      await SignUpRepository.instance.updateOtherDetails(
        firstName: meta['first_name'],
        lastName: meta['last_name'],
        gender: Gender.fromJson(meta['gender']),
        profilePic: includeProfilePic ? selectedImage : null,
      );

      Navigator.pushNamedAndRemoveUntil(
          context, OnboardingFriendsSuggestion.id, (_) => false,
          arguments: {'toLoadIntermidiateData': true});
    } catch (e, s) {
      handleError(
        e,
        stackTrace: s,
        id: AddProfilePic.id,
        showSnackBar: false,
      );
    }
    setState(() => isOverlayLoading = false);

    // Navigator.pushNamed(context, OnboardingFriendsSuggestion.id);
  }

  @override
  Widget build(BuildContext context) {
    final fullName = BlocProvider.of<SignUpBloc>(context).getFullName();

    return LoadingOverlay(
      isLoading: isOverlayLoading,
      child: Scaffold(
        appBar: AppBar(
          toolbarHeight: 52.h,
          actions: [
            TextButton(
              onPressed: () => _updateDetails(includeProfilePic: false),
              style: TextButton.styleFrom(
                overlayColor: Colors.transparent,
                splashFactory: NoSplash.splashFactory,
              ),
              child: Text(
                'skip',
                style: context.textTheme.labelXLarge?.copyWith(
                  color: context.tokens.contentPrimaryColor,
                ),
              ),
            )
          ],
        ),
        body: ListView(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          children: [
            SizedBox(height: 108.h),
            Text(
              'add a profile photo',
              textAlign: TextAlign.center,
              style: context.textTheme.headlineLarge?.copyWith(
                color: context.tokens.contentPrimaryColor,
              ),
            ),
            const SizedBox(height: 24),
            // CircleAvatar(
            //   radius: 74,
            //   backgroundColor: context.tokens.surfaceSecondaryColor,
            //   backgroundImage:
            //       selectedImage != null ? FileImage(selectedImage!) : null,
            //   child: selectedImage != null
            //       ? null
            //       : fullName == null
            //           ? Icon(
            //               Icons.add,
            //               size: 60,
            //               color: context.tokens.contentPrimaryColor,
            //             )
            //           : Text(
            //               getInitials(fullName),
            //               textAlign: TextAlign.center,
            //               style: context.textTheme.kalam?.copyWith(
            //                 color: context.tokens.contentPrimaryColor,
            //               ),
            //             ),
            // ),
            fullName == null
                ? Icon(
                    Icons.add,
                    size: 60,
                    color: context.tokens.contentPrimaryColor,
                  )
                : CustomImageHandler(
                    width: 148.w,
                    height: 148.h,
                    fontSizeFor: 148,
                    imageBuffer: selectedImage?.readAsBytesSync(),
                    fullName: fullName,
                    initialsBackgroundColor:
                        context.tokens.surfaceSecondaryColor,
                    initialsTextStyle: context.textTheme.kalamBig
                        ?.copyWith(color: context.tokens.contentPrimaryColor),
                  ),
            const SizedBox(height: 16),
            Text(
              'add a photo so your friends\ncan find you',
              textAlign: TextAlign.center,
              style: context.textTheme.labelLarge?.copyWith(
                color: context.tokens.contentPrimaryColor,
              ),
            ),
          ],
        ),
        bottomNavigationBar: Padding(
            padding: EdgeInsets.symmetric(vertical: 25.h, horizontal: 20.w),
            child: selectedImage == null
                ? Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CustomButton(
                          width: 320.w,
                          height: 48.h,
                          ontap: () async {
                            setState(() => isOverlayLoading = true);

                            try {
                              final hasPermission =
                                  await requestPhotosPermission();
                              if (hasPermission) {
                                final imgFile =
                                    await pickImage(ImageSource.gallery);
                                if (imgFile != null) _updateImage(imgFile);
                              }
                            } catch (e, s) {
                              handleError(
                                e,
                                stackTrace: s,
                                id: '${AddProfilePic.id}.gallery',
                                showSnackBar: false,
                              );
                            }

                            setState(() => isOverlayLoading = false);
                          },
                          child: Text(
                            'choose a photo',
                            style: context.textTheme.labelLarge
                                ?.copyWith(color: context.tokens.staticWhite),
                          )),
                      SizedBox(height: 12.h),
                      CustomButton(
                          width: 320.w,
                          height: 48.h,
                          ontap: () async {
                            setState(() => isOverlayLoading = true);

                            try {
                              final hasPermission =
                                  await handlePermission(Permission.camera);
                              if (hasPermission) {
                                final imgFile =
                                    await pickImage(ImageSource.camera);
                                if (imgFile != null) _updateImage(imgFile);
                              }
                            } catch (e, s) {
                              handleError(
                                e,
                                stackTrace: s,
                                id: '${AddProfilePic.id}.camera',
                                showSnackBar: false,
                              );
                            }

                            setState(() => isOverlayLoading = false);
                          },
                          child: Text(
                            'take a photo',
                            style: context.textTheme.labelLarge
                                ?.copyWith(color: context.tokens.staticWhite),
                          )),
                    ],
                  )
                : CustomButton(
                    height: 48.h,
                    width: 320.w,
                    ontap: () {
                      _updateDetails();
                    },
                    child: Text(
                      'continue',
                      style: context.textTheme.labelLarge
                          ?.copyWith(color: context.tokens.staticWhite),
                    ))),
      ),
    );
  }
}
