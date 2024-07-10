part of 'users_bloc.dart';

class UsersEvent {}

class UserInitializeEvent extends UsersEvent {}

class UserLoadedEvent extends UsersEvent {}

class UserAddEvent extends UsersEvent {
  final List<SuggestedUser> data;

  UserAddEvent({required this.data});
}
