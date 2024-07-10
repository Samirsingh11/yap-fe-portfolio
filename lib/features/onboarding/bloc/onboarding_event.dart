part of 'onboarding_bloc.dart';

abstract class OnboardingEvent {}

class OnboardingInitialize extends OnboardingEvent {}

class OnboardingUpdate extends OnboardingEvent {
  final int? age;
  final GradeStatus? gradeStatus;
  final Institution? institution;
  final double? latitude;
  final double? longitude;
  final bool? isInitialized;

  OnboardingUpdate(
      {this.age,
      this.gradeStatus,
      this.institution,
      this.latitude,
      this.longitude,
      this.isInitialized});
}
