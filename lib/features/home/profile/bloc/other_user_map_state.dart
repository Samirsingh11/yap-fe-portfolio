part of 'other_user_map_bloc.dart';

class OtherUserMapState {}

class OtherUserMapLoadedState extends OtherUserMapState {
  final Map<int, UserRelations> userMap;

  OtherUserMapLoadedState({required this.userMap});
}
