import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yap/features/home/questions/models/question.dart';
import 'package:yap/features/home/questions/models/question_main.dart';
import 'package:yap/features/home/questions/questions_repository.dart';
import 'package:yap/utils/custom_bloc_observer.dart';

part 'questions_event.dart';
part 'questions_state.dart';

class QuestionsBloc extends Bloc<QuestionsEvent, QuestionsState> {
  final QuestionsRepository _repo;

  QuestionsBloc(this._repo) : super(const QuestionsInitialState()) {
    on<QuestionsInitial>(_questionInitialize);
    on<QuestionsCompleted>(_questionCompleted);
  }

  void _questionInitialize(
      QuestionsInitial event, Emitter<QuestionsState> emit) async {
    try {
      emit(const QuestionLoading());

      final QuestionMain questions = await _repo.fetchQuestions();

      if (questions.totalQ != null) {
        emit(QuestionsLoaded(
            questions: questions.result!, totalQ: questions.totalQ!));
      } else {
        emit(QuestionsLoaded(
            nextPollIn: questions.nextPoll,
            coinsEarned: questions.coinsEarned));
      }
    } catch (e, s) {
      handleError(e, stackTrace: s);

      emit(const QuestionFailed());
    }
  }

  void _questionCompleted(
      QuestionsCompleted event, Emitter<QuestionsState> emit) {
    emit(QuestionsLoaded(nextPollIn: event.nextPollTime, questions: []));
  }
}
