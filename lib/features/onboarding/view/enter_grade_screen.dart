import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yap/features/auth/enum/grade_status.dart';
import 'package:yap/features/onboarding/bloc/onboarding_bloc.dart';
import 'package:yap/features/onboarding/view/pick_institution_screen.dart';
import 'package:yap/theme/theme_extensions.dart';
import 'package:yap/widgets/gradient_button.dart';

class EnterGradeScreen extends StatefulWidget {
  static const id = 'EnterGradeScreen';

  const EnterGradeScreen({
    super.key,
    required this.latitude,
    required this.longitude,
  });

  final double latitude;
  final double longitude;

  @override
  State<EnterGradeScreen> createState() => _EnterGradeScreenState();
}

class _EnterGradeScreenState extends State<EnterGradeScreen> {
  @override
  void setState(VoidCallback fn) {
    if (mounted) super.setState(fn);
  }

  bool _showYears = false;

  GradeStatus? _selectedGrade;

  void _onSelectGrade(GradeStatus grade) {
    _selectedGrade = grade;

    BlocProvider.of<OnboardingBloc>(
      context,
      listen: false,
    ).add(OnboardingUpdate(gradeStatus: _selectedGrade));

    setState(() {});

    Navigator.pushNamed(
      context,
      PickInstitutionScreen.id,
      arguments: {
        'latitude': widget.latitude,
        'longitude': widget.longitude,
        'gradeStatus': _selectedGrade,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: Center(
        child: ListView(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          children: [
            Text(
              'what grade are you in?',
              textAlign: TextAlign.center,
              style: context.textTheme.headlineLarge?.copyWith(
                color: context.tokens.contentPrimaryColor,
              ),
            ),
            const SizedBox(height: 48),
            if (_showYears) ...{
              ...{
                GradeStatus.year1,
                GradeStatus.year2,
                GradeStatus.year3,
                GradeStatus.year4,
                GradeStatus.others,
              }.map(
                (grade) => Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    GradientButton(
                      text: grade.name,
                      applyGradient: _selectedGrade == grade,
                      onTap: () => _onSelectGrade(grade),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
              GradientButton(
                text: 'high school',
                applyGradient: false,
                onTap: () => setState(() {
                  _selectedGrade = null;
                  _showYears = false;
                }),
              )
            } else ...{
              ...{
                GradeStatus.grade9,
                GradeStatus.grade10,
                GradeStatus.grade11,
                GradeStatus.grade12,
              }.map(
                (grade) => Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    GradientButton(
                      text: grade.name,
                      applyGradient: _selectedGrade == grade,
                      onTap: () => _onSelectGrade(grade),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
              GradientButton(
                text: 'not in high school',
                applyGradient: false,
                onTap: () => setState(() {
                  _selectedGrade = null;
                  _showYears = true;
                }),
              ),
            },
          ],
        ),
      ),
    );
  }
}
