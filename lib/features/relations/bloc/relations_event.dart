part of 'relations_bloc.dart';

class RelationsEvent {}

class RelationUpdateEvent extends RelationsEvent {
  RelationUpdateEvent(
      {required this.id, required this.action, required this.newStatus});

  final int id;
  final RelationActionTypeEnum action;
  final RelationsStatusEnum newStatus;
}
