part of 'onboarding_bloc.dart';

abstract class OnboardingState {}

class OnboardingInitial extends OnboardingState {}

class OnBoardingDataLoading extends OnboardingState {}

class OnboardingLoaded extends OnboardingState {
  final Map<String, dynamic> data;
  final bool isCompleted;
  final bool? isInitialized;

  OnboardingLoaded(
      {required this.data, required this.isCompleted, this.isInitialized});
}
