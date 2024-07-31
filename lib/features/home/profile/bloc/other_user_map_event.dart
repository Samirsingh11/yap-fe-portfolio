part of 'other_user_map_bloc.dart';

class OtherUserMapEvent {}

class OtherUserMapAddUserEvent extends OtherUserMapEvent {
  final int userId;

  OtherUserMapAddUserEvent({required this.userId});
}
