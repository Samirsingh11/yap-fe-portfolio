part of 'onboarding_bloc.dart';

abstract class OnboardingState {}

class OnboardingInitial extends OnboardingState {}

class OnboardingLoaded extends OnboardingState {
  final Map<String, dynamic> data;

  OnboardingLoaded({required this.data});
}
