part of 'relations_bloc.dart';

class RelationsState {}

class RelationLoaded extends RelationsState {
  RelationLoaded({required this.data});

  final Map<int, RelationsStatusEnum> data;
}
