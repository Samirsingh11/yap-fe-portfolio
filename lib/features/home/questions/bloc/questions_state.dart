part of 'questions_bloc.dart';

class QuestionsState {
  const QuestionsState();
}

class QuestionsInitialState extends QuestionsState {
  const QuestionsInitialState();
}

class QuestionLoading extends QuestionsState {
  const QuestionLoading();
}

class QuestionsLoaded extends QuestionsState {
  final List<Question>? questions;
  final int? totalQ;
  final int? nextPollIn;

  const QuestionsLoaded({this.questions, this.totalQ, this.nextPollIn});
}

class QuestionFailed extends QuestionsState {
  const QuestionFailed();
}
