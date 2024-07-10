part of 'onboarding_suggestions_bloc.dart';

class OnboardingSuggestionsEvent {}

class OnboardingSuggestionInitialize extends OnboardingSuggestionsEvent {}

class OnboardingSuggestionLoaded extends OnboardingSuggestionsEvent {
  OnboardingSuggestionLoaded({required this.data});

  final Map<String, OnBoardingUserResponse> data;
}
