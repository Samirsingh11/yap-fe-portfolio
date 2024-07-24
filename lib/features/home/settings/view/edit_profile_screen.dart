import 'package:flutter/material.dart';
import 'package:yap/features/sign_up/enum/gender.dart';
import 'package:yap/theme/theme_extensions.dart';
import 'package:yap/widgets/bottom_sheet/custom_bottom_sheet.dart';
import 'package:yap/widgets/bottom_sheet_handle_bar.dart';
import 'package:yap/widgets/custom_cached_network_image.dart';
import 'package:yap/widgets/custom_svg_icon.dart';
import 'package:yap/widgets/gradient_button.dart';

class EditProfileScreen extends StatefulWidget {
  static const id = 'EditProfileScreen';

  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  @override
  void setState(VoidCallback fn) {
    if (mounted) super.setState(fn);
  }

  final TextEditingController _fName = TextEditingController(text: 'Michael');
  final TextEditingController _lName = TextEditingController(text: 'John');

  Gender _selectedGender = Gender.boy;

  @override
  void dispose() {
    _fName.dispose();
    _lName.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const InputBorder fieldBorder = OutlineInputBorder(
      borderRadius: BorderRadius.all(
        Radius.circular(8.0),
      ),
      borderSide: BorderSide(
        width: 0,
        style: BorderStyle.none,
      ),
    );

    final fieldDecoration = InputDecoration(
      border: fieldBorder,
      enabledBorder: fieldBorder,
      focusedBorder: fieldBorder,
      errorBorder: fieldBorder,
      disabledBorder: fieldBorder,
      focusedErrorBorder: InputBorder.none,
      hintStyle: context.textTheme.labelMedium?.copyWith(
        color: context.tokens.contentTertiaryColor,
      ),
      fillColor: context.tokens.surfaceSecondaryColor,
      filled: true,
      counter: const SizedBox.shrink(),
    );

    final decoration = BoxDecoration(
      borderRadius: BorderRadius.circular(8.0),
      color: context.tokens.surfaceSecondaryColor,
    );

    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        title: const Text('edit profile'),
        shape: UnderlineInputBorder(
          borderSide: BorderSide(
            width: 1,
            color: context.tokens.borderSecondary,
          ),
        ),
        actions: [
          GradientButton.compactAndRounded(
            text: 'save',
            onTap: null,
            applyGradient: true,
            padding: const EdgeInsets.symmetric(
              horizontal: 27.5,
            ).copyWith(top: 8, bottom: 10),
          ),
          const SizedBox(width: 20),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Stack(
                children: [
                  const SizedBox(
                    width: 104,
                    height: 104,
                    child: CustomCachedNetworkImage(
                      url: null,
                      initials: 'MJ',
                      isCircle: true,
                      padding: 0,
                    ),
                  ),
                  Positioned(
                    left: 76,
                    bottom: 76,
                    child: GestureDetector(
                      onTap: () {
                        showCustomBottomSheet(
                          context,
                          showCrossButton: false,
                          builder: (context) => Container(
                            color: context.tokens.surfacePrimaryColor,
                            child: Column(
                              children: [
                                BottomSheetHandleBar(
                                  color: context.tokens.surfaceTertiaryColor,
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 20,
                                    vertical: 16,
                                  ),
                                  child: Row(
                                    children: [
                                      CustomSvgIcon(
                                        'assets/icons/camera.svg',
                                        height: 20,
                                        width: 20,
                                        color:
                                            context.tokens.contentPrimaryColor,
                                      ),
                                      const SizedBox(width: 12),
                                      Text(
                                        'camera',
                                        style: context.textTheme.paragraphLarge
                                            ?.copyWith(
                                          color: context
                                              .tokens.contentPrimaryColor,
                                        ),
                                      )
                                    ],
                                  ),
                                ),
                                const Divider(),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 20,
                                    vertical: 16,
                                  ),
                                  child: Row(
                                    children: [
                                      CustomSvgIcon(
                                        'assets/icons/gallery.svg',
                                        height: 20,
                                        width: 20,
                                        color:
                                            context.tokens.contentPrimaryColor,
                                      ),
                                      const SizedBox(width: 12),
                                      Text(
                                        'gallery',
                                        style: context.textTheme.paragraphLarge
                                            ?.copyWith(
                                          color: context
                                              .tokens.contentPrimaryColor,
                                        ),
                                      )
                                    ],
                                  ),
                                ),
                                // TODO: update
                                if (true) ...{
                                  const Divider(),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 20,
                                      vertical: 16,
                                    ),
                                    child: Row(
                                      children: [
                                        CustomSvgIcon(
                                          'assets/icons/delete.svg',
                                          height: 20,
                                          width: 20,
                                          color:
                                              context.tokens.contentDangerColor,
                                        ),
                                        const SizedBox(width: 12),
                                        Text(
                                          'delete profile picture',
                                          style: context
                                              .textTheme.paragraphLarge
                                              ?.copyWith(
                                            color: context
                                                .tokens.contentDangerColor,
                                          ),
                                        )
                                      ],
                                    ),
                                  ),
                                },
                                const SizedBox(height: 8),
                              ],
                            ),
                          ),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: context.tokens.surfacePrimaryColor,
                          border:
                              Border.all(color: context.tokens.borderPrimary),
                        ),
                        child: CustomSvgIcon(
                          'assets/icons/pencil-02.svg',
                          height: 16,
                          width: 16,
                          color: context.tokens.contentTertiaryColor,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),
            Text(
              'YOUR NAME',
              style: context.textTheme.labelSmall?.copyWith(
                color: context.tokens.contentTertiaryColor,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: ListenableBuilder(
                    listenable: _fName,
                    builder: (context, _) => TextField(
                      controller: _fName,
                      maxLength: 20,
                      style: context.textTheme.labelMedium?.copyWith(
                        color: context.tokens.contentPrimaryColor,
                      ),
                      decoration: fieldDecoration.copyWith(
                        hintText: 'First Name',
                        suffixText: (20 - _fName.text.length).toString(),
                        suffixStyle: context.textTheme.labelSmall?.copyWith(
                          color: context.tokens.contentTertiaryColor,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ListenableBuilder(
                    listenable: _lName,
                    builder: (context, _) => TextField(
                      controller: _lName,
                      maxLength: 20,
                      style: context.textTheme.labelMedium?.copyWith(
                        color: context.tokens.contentPrimaryColor,
                      ),
                      decoration: fieldDecoration.copyWith(
                        hintText: 'last Name',
                        suffixText: (20 - _lName.text.length).toString(),
                        suffixStyle: context.textTheme.labelSmall?.copyWith(
                          color: context.tokens.contentTertiaryColor,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              'PHONE NUMBER',
              style: context.textTheme.labelSmall?.copyWith(
                color: context.tokens.contentTertiaryColor,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              width: MediaQuery.sizeOf(context).width,
              decoration: decoration,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 15),
              child: Row(
                children: [
                  Text(
                    '+1 0000000000',
                    style: context.textTheme.labelMedium?.copyWith(
                      color: context.tokens.contentPrimaryColor,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Spacer(),
                  InkWell(
                    onTap: () {
                      // TODO: edit phone number
                    },
                    child: Row(
                      children: [
                        CustomSvgIcon(
                          'assets/icons/edit.svg',
                          height: 14,
                          width: 14,
                          color: context.tokens.contentTertiaryColor,
                        ),
                        const SizedBox(width: 2),
                        Text(
                          'edit',
                          style: context.textTheme.labelMedium?.copyWith(
                            color: context.tokens.contentTertiaryColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'GENDER',
              style: context.textTheme.labelSmall?.copyWith(
                color: context.tokens.contentTertiaryColor,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                for (final gender in Gender.values) ...{
                  GradientButton.compactAndRounded(
                    text: gender.name,
                    prefixIcon: SizedBox(
                      height: 20,
                      width: 20,
                      child: Image.asset(gender.inboxAssetPath),
                    ),
                    disabledTextColor: context.tokens.contentPrimaryColor,
                    onTap: () => setState(() => _selectedGender = gender),
                    applyGradient: _selectedGender == gender,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                    ).copyWith(top: 8, bottom: 10),
                  ),
                  const SizedBox(width: 8),
                }
              ],
            ),
            const SizedBox(height: 16),
            Text(
              'GRADE',
              style: context.textTheme.labelSmall?.copyWith(
                color: context.tokens.contentTertiaryColor,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              width: MediaQuery.sizeOf(context).width,
              decoration: decoration,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 15),
              child: Row(
                children: [
                  Text(
                    '8th grade',
                    style: context.textTheme.labelMedium?.copyWith(
                      color: context.tokens.contentPrimaryColor,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'SCHOOL',
              style: context.textTheme.labelSmall?.copyWith(
                color: context.tokens.contentTertiaryColor,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              width: MediaQuery.sizeOf(context).width,
              decoration: decoration,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 15),
              child: Row(
                children: [
                  Flexible(
                    child: Text(
                      'King Martin Luther High School, Queens Village, New York Queens Village, New York Queens Village, New York',
                      style: context.textTheme.labelMedium?.copyWith(
                        color: context.tokens.contentPrimaryColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
