part of 'profile_recommendations_bloc.dart';

class ProfileRecommendationsEvent {}

class ProfileRecommendationsEventLoad extends ProfileRecommendationsEvent {
  final int userId;
  final bool? refresh;
  final bool? loadMore;

  ProfileRecommendationsEventLoad(
      {required this.userId, this.refresh, this.loadMore});
}

class ProfileRecommendationsEventCross extends ProfileRecommendationsEvent {
  final int userId;

  ProfileRecommendationsEventCross({required this.userId});
}
