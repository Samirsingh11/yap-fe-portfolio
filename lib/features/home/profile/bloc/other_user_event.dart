part of 'other_user_bloc.dart';

class OtherUserEvent {}

class OtherUserInitialEvent extends OtherUserEvent {}

class OtherUserInitializeEvent extends OtherUserEvent {
  final int userId;

  OtherUserInitializeEvent({required this.userId});
}
