part of 'other_user_map_bloc.dart';

class OtherUserMapEvent {}

class OtherUserMapAddUserEvent extends OtherUserMapEvent {
  final int userId;
  bool? forceTrue;

  OtherUserMapAddUserEvent({required this.userId, this.forceTrue});
}

class OtherUserMapEventUpdateUser extends OtherUserMapEvent {
  final int userId;
  int? friendCount;
  int? yapCount;
  String? defaultInviteLink;

  OtherUserMapEventUpdateUser(
      {required this.userId,
      this.friendCount,
      this.defaultInviteLink,
      this.yapCount});
}
