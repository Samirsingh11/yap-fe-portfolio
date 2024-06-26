part of 'onboarding_bloc.dart';

abstract class OnboardingEvent {}

class OnboardingUpdate extends OnboardingEvent {
  final int? age;
  final GradeStatus? gradeStatus;
  final Institution? institution;
  final double? latitude;
  final double? longitude;

  OnboardingUpdate({
    this.age,
    this.gradeStatus,
    this.institution,
    this.latitude,
    this.longitude,
  });
}
