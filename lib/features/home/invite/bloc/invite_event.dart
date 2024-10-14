part of 'invite_bloc.dart';

class InviteEvent {}

class InviteEventInitialize extends InviteEvent {
  final Map<String, InviteScreenData>? inviteScreenData;
  final ToInviteData? toInviteScreenData;

  final List<YapContact>? contact;
  final Map<int, int>? numberId;

  InviteEventInitialize(
      {this.inviteScreenData,
      this.toInviteScreenData,
      this.contact,
      this.numberId});
}

class InviteEventUpdateInvite extends InviteEvent {
  final YapContact contact;
  final int numberId;

  InviteEventUpdateInvite({required this.contact, required this.numberId});
}
