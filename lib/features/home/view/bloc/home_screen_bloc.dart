import 'package:bloc/bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'home_screen_event.dart';
part 'home_screen_state.dart';

class HomeScreenBloc extends Bloc<HomeScreenEvent, HomeScreenState> {
  HomeScreenBloc() : super(HomeScreenLoadedState(pageIdx: 2)) {
    on<HomeScreenNewPageEvent>(_onUpdatePageIdx);
    on<HomeScreenQuestionAttemptedEvent>(_questionsAttempted);
  }

  void _onUpdatePageIdx(
      HomeScreenNewPageEvent event, Emitter<HomeScreenState> emit) {
    final attemptedOldState =
        (state as HomeScreenLoadedState).questionsAttempted;
    emit(HomeScreenLoadedState(
        pageIdx: event.pageId, questionsAttempted: attemptedOldState));
  }

  void _questionsAttempted(
      HomeScreenQuestionAttemptedEvent event, Emitter<HomeScreenState> emit) {
    final oldStatePageIdx = (state as HomeScreenLoadedState).pageIdx;

    emit(HomeScreenLoadedState(
        pageIdx: oldStatePageIdx, questionsAttempted: event.attempted));
  }
}
