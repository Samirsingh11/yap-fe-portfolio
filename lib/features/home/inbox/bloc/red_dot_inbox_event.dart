part of 'red_dot_inbox_bloc.dart';

class RedDotInboxEvent {}

class RedDotInboxEventIntialise extends RedDotInboxEvent {}

class RedDotInboxEventUpdate extends RedDotInboxEvent {
  final int? inbox;
  final int? activity;
  final bool? addFriendScreenRedDot;
  final bool replace;

  RedDotInboxEventUpdate(
      {this.inbox,
      this.activity,
      this.addFriendScreenRedDot,
      this.replace = false});
}
