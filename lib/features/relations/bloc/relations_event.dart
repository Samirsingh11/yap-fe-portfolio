part of 'relations_bloc.dart';

class RelationsEvent {}

class RelationUpdateEvent extends RelationsEvent {
  RelationUpdateEvent(
      {required this.id, required this.action, required this.newStatus});

  final int id;
  final RelationActionTypeEnum action;
  final RelationsStatusEnum newStatus;
}

class RelationUpdateOnlyStatus extends RelationsEvent {
  RelationUpdateOnlyStatus({required this.id, required this.status});

  final int id;
  final RelationsStatusEnum status;
}
