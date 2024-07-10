part of 'onboarding_suggestions_bloc.dart';

class OnboardingSuggestionsState {}

class OnboardingSuggestionsInitial extends OnboardingSuggestionsState {}

class OnboardingSuggestionsLoaded extends OnboardingSuggestionsState {
  final Map<String, OnBoardingUserResponse> data;

  OnboardingSuggestionsLoaded({required this.data});
}
