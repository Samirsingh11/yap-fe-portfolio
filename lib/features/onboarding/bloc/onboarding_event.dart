part of 'onboarding_bloc.dart';

abstract class OnboardingEvent {}

class OnboardingUpdate extends OnboardingEvent {
  final int? age;
  final GradeStatus? gradeStatus;
  final Institution? institution;

  OnboardingUpdate({this.age, this.gradeStatus, this.institution});
}
