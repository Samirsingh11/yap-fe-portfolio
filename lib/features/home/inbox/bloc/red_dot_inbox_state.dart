part of 'red_dot_inbox_bloc.dart';

class RedDotInboxState {}

class RedDotInboxStateInitial extends RedDotInboxState {}

class RedDotInboxStateLoaded extends RedDotInboxState {
  final DripCount data;

  RedDotInboxStateLoaded({required this.data});
}
