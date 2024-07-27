part of 'other_user_map_bloc.dart';

class OtherUserMapEvent {}

class OtherUserMapAddUserEvent extends OtherUserMapEvent {
  final User user;

  OtherUserMapAddUserEvent({required this.user});
}
