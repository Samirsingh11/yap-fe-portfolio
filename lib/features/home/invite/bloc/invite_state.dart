part of 'invite_bloc.dart';

class InviteState {}

class InviteStateInitial extends InviteState {}

class InviteStateLoaded extends InviteState {
  final DateTime? lastLoadedAt;
  final Map<String, InviteScreenData>? inviteScreenData;
  final ToInviteData? toInviteScreenData;
  final List<YapContact> alreadyInvited;
  final Map<int, int> alreadyInvitedMap;

  InviteStateLoaded(
      {required this.lastLoadedAt,
      required this.inviteScreenData,
      required this.toInviteScreenData,
      required this.alreadyInvited,
      required this.alreadyInvitedMap});
}
