import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:yap/features/onboarding/bloc/onboarding_bloc.dart';
import 'package:yap/features/onboarding/view/enter_grade_screen.dart';
import 'package:yap/features/onboarding/view/grant_location_permission_screen.dart';
import 'package:yap/features/onboarding/widgets/onboarding_text_field.dart';
import 'package:yap/theme/theme_extensions.dart';
import 'package:yap/utils/globals.dart';
import 'package:yap/widgets/custom_button.dart';
import 'package:yap/widgets/custom_snack_bar.dart';

class EnterAgeScreen extends StatefulWidget {
  static const id = 'EnterAgeScreen';

  const EnterAgeScreen({super.key, required this.fromInit});

  final bool fromInit;

  @override
  State<EnterAgeScreen> createState() => _EnterAgeScreen();
}

class _EnterAgeScreen extends State<EnterAgeScreen> {
  final TextEditingController _ageController = TextEditingController();

  @override
  void setState(VoidCallback fn) {
    if (mounted) super.setState(fn);
  }

  bool isAgeValid = false;

  void _onChangeAction(BuildContext context,
      {int? age, bool navigate = true, bool fromInit = false}) {
    age = age ?? int.tryParse(_ageController.text)!;

    BlocProvider.of<OnboardingBloc>(
      context,
      listen: false,
    ).add(OnboardingUpdate(age: age));

    if (navigate) {
      Navigator.pushNamed(
        context,
        GrantLocationPermissionScreen.id,
        arguments: {
          'onPermissionGrant': (_, latitude, longitude) {
            BlocProvider.of<OnboardingBloc>(
              context,
              listen: false,
            ).add(
              OnboardingUpdate(
                latitude: latitude,
                longitude: longitude,
              ),
            );

            Navigator.pushReplacementNamed(
              context,
              EnterGradeScreen.id,
              arguments: {
                'latitude': latitude,
                'longitude': longitude,
                'fromInit': fromInit
              },
            );
          },
        },
      );
    }
  }

  void _checkAgeAndNavigate(BuildContext context) async {
    final onBoardingBlocState =
        BlocProvider.of<OnboardingBloc>(context, listen: false).state;
    if (onBoardingBlocState is OnboardingLoaded) {
      final blockData = onBoardingBlocState.data;
      final age = blockData.isNotEmpty ? blockData['age'] : null;
      if (age != null) {
        _ageController.text = age.toString();
        isAgeValid = true;
        setState(() {});

        _onChangeAction(context,
            navigate: widget.fromInit, fromInit: widget.fromInit);
      } else {
        Globals.mixpannel?.track('enter age page landed');
      }
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkAgeAndNavigate(context);
    });
  }

  @override
  void dispose() {
    _ageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: Column(
        children: [
          Expanded(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: Column(
                children: [
                  SizedBox(height: 135.h),
                  Text(
                    'how old are you?',
                    textAlign: TextAlign.center,
                    style: context.textTheme.headlineLarge?.copyWith(
                      color: context.tokens.contentPrimaryColor,
                    ),
                  ),
                  SizedBox(height: 16.h),
                  OnboardingTextField(
                    controller: _ageController,
                    autofocus: true,
                    hintText: '18',
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(2),
                    ],
                    onChanged: (value) {
                      if (value.length == 2) {
                        final age = int.tryParse(value);

                        isAgeValid = false;
                        if (age == null) return;
                        if (age < 13) {
                          showErrorSnackBar(
                            'The app only works for users above 12!',
                          );
                          isAgeValid = false;
                          return;
                        }

                        isAgeValid = true;
                        _onChangeAction(context);
                      } else {
                        isAgeValid = false;
                      }
                      setState(() {});
                    },
                    keyboardType: TextInputType.number,
                  ),
                ],
              ),
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: EdgeInsets.only(bottom: 20.h),
              child: Opacity(
                opacity: isAgeValid ? 1 : 0.5,
                child: CustomButton(
                  width: 320.w,
                  height: 48.h,
                  child: Text(
                    'continue',
                    style: context.textTheme.labelLarge
                        ?.copyWith(color: context.tokens.staticWhite),
                  ),
                  ontap: () {
                    if (_ageController.text.length == 2 && isAgeValid) {
                      final age = int.tryParse(_ageController.text);

                      if (age == null) return;
                      if (age < 13) {
                        showErrorSnackBar(
                          'The app only works for users above 12!',
                        );
                        return;
                      }

                      _onChangeAction(context);
                    }
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
