import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yap/features/onboarding/bloc/onboarding_bloc.dart';
import 'package:yap/features/onboarding/view/enter_grade_screen.dart';
import 'package:yap/features/onboarding/view/grant_location_permission_screen.dart';
import 'package:yap/features/onboarding/widgets/onboarding_text_field.dart';
import 'package:yap/theme/theme_extensions.dart';

class EnterAgeScreen extends StatelessWidget {
  static const id = 'EnterAgeScreen';

  const EnterAgeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(toolbarHeight: 0),
      extendBodyBehindAppBar: true,
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Center(
          child: ListView(
            shrinkWrap: true,
            children: [
              Text(
                'how old are you?',
                textAlign: TextAlign.center,
                style: context.textTheme.headlineLarge?.copyWith(
                  color: context.tokens.contentPrimaryColor,
                ),
              ),
              const SizedBox(height: 16),
              OnboardingTextField(
                autofocus: true,
                hintText: '18',
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(2),
                ],
                onChanged: (value) {
                  if (value.length == 2) {
                    final age = int.tryParse(value);
                    if (age == null) return;

                    BlocProvider.of<OnboardingBloc>(
                      context,
                      listen: false,
                    ).add(OnboardingUpdate(age: age));

                    Navigator.pushNamed(
                      context,
                      GrantLocationPermissionScreen.id,
                      arguments: {
                        'onPermissionGrant': (context, latitude, longitude) {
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
                            },
                          );
                        },
                      },
                    );
                  }
                },
                keyboardType: TextInputType.number,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
