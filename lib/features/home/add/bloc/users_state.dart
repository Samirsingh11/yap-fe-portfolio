part of 'users_bloc.dart';

class UsersState {}

class UserLoadedState extends UsersState {
  UserLoadedState({required this.data});

  final Map<int, SuggestedUser> data;
}
