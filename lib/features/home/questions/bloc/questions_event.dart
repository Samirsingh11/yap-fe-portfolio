part of 'questions_bloc.dart';

class QuestionsEvent {}

class QuestionsInitial extends QuestionsEvent {}

class QuestionsCompleted extends QuestionsEvent {
  final int nextPollTime;

  QuestionsCompleted({required this.nextPollTime});
}
