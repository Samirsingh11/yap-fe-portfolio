part of 'questions_bloc.dart';

@immutable
abstract class QuestionsState {
  const QuestionsState();
}

class QuestionsInitial extends QuestionsState {
  const QuestionsInitial();
}

class QuestionsLoaded extends QuestionsState {
  final List<Question> questions;

  const QuestionsLoaded({
    required this.questions,
  });
}
