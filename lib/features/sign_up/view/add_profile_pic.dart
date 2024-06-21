import 'dart:io' show File;

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:yap/theme/theme_extensions.dart';
import 'package:yap/utils/custom_bloc_observer.dart';
import 'package:yap/utils/generics.dart';
import 'package:yap/widgets/gradient_button.dart';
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
  Widget build(BuildContext context) {
    return LoadingOverlay(
      isLoading: isOverlayLoading,
      child: Scaffold(
        appBar: AppBar(
          actions: [
            TextButton(
              onPressed: () {},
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
            const SizedBox(height: 108),
            Text(
              'add a profile photo',
              textAlign: TextAlign.center,
              style: context.textTheme.headlineLarge?.copyWith(
                color: context.tokens.contentPrimaryColor,
              ),
            ),
            const SizedBox(height: 24),
            CircleAvatar(
              radius: 74,
              backgroundColor: context.tokens.surfaceSecondaryColor,
              backgroundImage:
                  selectedImage != null ? FileImage(selectedImage!) : null,
              child: selectedImage != null
                  ? null
                  : Text(
                      // TODO: update font
                      'AS',
                      textAlign: TextAlign.center,
                      style: context.textTheme.headlineLarge?.copyWith(
                        color: context.tokens.contentPrimaryColor,
                      ),
                    ),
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
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              GradientButton(
                text: 'choose a photo',
                onTap: () async {
                  setState(() => isOverlayLoading = true);

                  try {
                    final hasPermission = await requestPhotosPermission();
                    if (hasPermission) {
                      final imgFile = await pickImage(ImageSource.gallery);
                      if (imgFile != null) {
                        setState(() => selectedImage = imgFile);
                      }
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
              ),
              const SizedBox(height: 12),
              GradientButton(
                text: 'take a photo',
                onTap: () async {
                  setState(() => isOverlayLoading = true);

                  try {
                    final hasPermission =
                        await handlePermission(Permission.camera);
                    if (hasPermission) {
                      final imgFile = await pickImage(ImageSource.camera);
                      if (imgFile != null) {
                        setState(() => selectedImage = imgFile);
                      }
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
              ),
            ],
          ),
        ),
      ),
    );
  }
}
