part of 'profile_recommendations_bloc.dart';

class ProfileRecommendationsState {}

class ProfileRecommendationsStateInitial extends ProfileRecommendationsState {}

class ProfileRecommendationsStateLoaded extends ProfileRecommendationsState {
  final Map<int, ProfileSuggestionResponse> data;

  ProfileRecommendationsStateLoaded({required this.data});
}
