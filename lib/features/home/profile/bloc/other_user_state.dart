part of 'other_user_bloc.dart';

class OtherUserState {}

class OtherUserStateInitial extends OtherUserState {}

class OtherUserStateLoaded extends OtherUserState {
  final UserRelations user;

  OtherUserStateLoaded({required this.user});
}

class OtherUserStateLoading extends OtherUserState {}

class OtherUserStateFailed extends OtherUserState {}
