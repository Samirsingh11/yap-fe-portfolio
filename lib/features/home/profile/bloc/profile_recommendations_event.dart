part of 'profile_recommendations_bloc.dart';

class ProfileRecommendationsEvent {}

class ProfileRecommendationsEventLoad extends ProfileRecommendationsEvent {
  final int userId;
  final bool? refresh;

  ProfileRecommendationsEventLoad({required this.userId, this.refresh});
}

class ProfileRecommendationsEventCross extends ProfileRecommendationsEvent {
  final int userId;

  ProfileRecommendationsEventCross({required this.userId});
}
