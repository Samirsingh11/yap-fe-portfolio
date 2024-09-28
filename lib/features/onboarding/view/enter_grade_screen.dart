import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:yap/features/auth/enum/grade_status.dart';
import 'package:yap/features/onboarding/bloc/onboarding_bloc.dart';
import 'package:yap/features/onboarding/view/pick_institution_screen.dart';
import 'package:yap/theme/theme_extensions.dart';
import 'package:yap/utils/globals.dart';
import 'package:yap/widgets/custom_button.dart';
import 'package:yap/widgets/gradient_button.dart';

class EnterGradeScreen extends StatefulWidget {
  static const id = 'EnterGradeScreen';

  const EnterGradeScreen(
      {super.key,
      this.latitude,
      this.longitude,
      this.onChange,
      this.fromEditScreen,
      this.fromInit});

  final Function(String fieldName, dynamic change)? onChange;

  final bool? fromInit;
  final bool? fromEditScreen;
  final double? latitude;
  final double? longitude;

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

  void _onSelectGrade(GradeStatus grade,
      {bool navigate = true, bool? fromInit}) {
    _selectedGrade = grade;

    if (widget.fromEditScreen != true) {
      BlocProvider.of<OnboardingBloc>(
        context,
        listen: false,
      ).add(OnboardingUpdate(gradeStatus: _selectedGrade));
    }

    setState(() {});

    if (navigate) {
      Navigator.pushNamed(
        context,
        PickInstitutionScreen.id,
        arguments: {
          'latitude': widget.latitude,
          'longitude': widget.longitude,
          'gradeStatus': _selectedGrade,
          'inCollege': _showYears,
          'fromEditScreen': widget.fromEditScreen,
          'onChange': widget.onChange,
          'fromInit': fromInit
        },
      );
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkDataAndNavigate();
    });
  }

  void _checkDataAndNavigate() {
    final onBoardingBlocState =
        BlocProvider.of<OnboardingBloc>(context, listen: false).state;
    if (onBoardingBlocState is OnboardingLoaded) {
      String? gradeStatusStr = onBoardingBlocState.data['grade_status'];

      if (gradeStatusStr != null) {
        final GradeStatus gradeStatus = GradeStatus.fromName(gradeStatusStr);
        final bool show_year = [
          GradeStatus.year1,
          GradeStatus.year2,
          GradeStatus.year3,
          GradeStatus.year4,
          GradeStatus.others
        ].contains(gradeStatus)
            ? true
            : false;

        _showYears = show_year;
        _onSelectGrade(gradeStatus,
            navigate: widget.fromInit == true,
            fromInit: widget.fromInit == true);
      }
      if (!(widget.fromInit == true && gradeStatusStr != null)) {
        Globals.mixpannel?.track('enter grade page landed');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: Center(
        child: ListView(
          // shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.symmetric(horizontal: 20.w),
          children: [
            SizedBox(
              height: 135.h,
            ),
            Text(
              _showYears ? 'what year are you in?' : 'what grade are you in?',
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
                    // GradientButton(
                    //   text: grade.name,
                    //   textColor: context.tokens.contentPrimaryColor,
                    //   applyGradient: _selectedGrade == grade,
                    //   onTap: () {

                    //   },
                    // ),
                    CustomButton(
                      ontap: () {
                        if (widget.fromEditScreen != true) {
                          BlocProvider.of<OnboardingBloc>(
                            context,
                            listen: false,
                          ).add(
                            OnboardingUpdate(isInitialized: false),
                          );
                        }
                        _onSelectGrade(grade);
                      },
                      width: 320.w,
                      height: 48.h,
                      useGradient: _selectedGrade == grade,
                      solidColor: _selectedGrade == grade
                          ? null
                          : context.tokens.surfaceSecondaryColor,
                      borderColor: _selectedGrade == grade
                          ? null
                          : context.tokens.surfaceSecondaryColor,
                      child: Text(grade.name,
                          style: context.textTheme.labelLarge?.copyWith(
                              color: _selectedGrade == grade
                                  ? context.tokens.staticWhite
                                  : context.tokens.contentPrimaryColor)),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
              CustomButton(
                ontap: () {
                  _selectedGrade = null;
                  _showYears = false;
                  setState(() {});
                },
                width: 320.w,
                height: 48.h,
                useGradient: false,
                solidColor: context.tokens.surfaceSecondaryColor,
                borderColor: context.tokens.surfaceSecondaryColor,
                child: Text('in high school',
                    style: context.textTheme.labelLarge
                        ?.copyWith(color: context.tokens.contentPrimaryColor)),
              ),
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
                    CustomButton(
                      width: 320.w,
                      height: 48.h,
                      ontap: () {
                        if (widget.fromEditScreen != true) {
                          BlocProvider.of<OnboardingBloc>(
                            context,
                            listen: false,
                          ).add(
                            OnboardingUpdate(isInitialized: false),
                          );
                        }
                        _onSelectGrade(grade);
                      },
                      useGradient: _selectedGrade == grade,
                      solidColor: _selectedGrade == grade
                          ? null
                          : context.tokens.surfaceSecondaryColor,
                      borderColor: _selectedGrade == grade
                          ? null
                          : context.tokens.surfaceSecondaryColor,
                      child: Text(grade.name,
                          style: context.textTheme.labelLarge?.copyWith(
                              color: _selectedGrade == grade
                                  ? context.tokens.staticWhite
                                  : context.tokens.contentPrimaryColor)),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
              CustomButton(
                ontap: () {
                  _selectedGrade = null;
                  _showYears = true;
                  setState(() {});
                },
                width: 320.w,
                height: 48.h,
                useGradient: false,
                solidColor: context.tokens.surfaceSecondaryColor,
                borderColor: context.tokens.surfaceSecondaryColor,
                child: Text('not in high school',
                    style: context.textTheme.labelLarge
                        ?.copyWith(color: context.tokens.contentPrimaryColor)),
              ),
            },
          ],
        ),
      ),
    );
  }
}
