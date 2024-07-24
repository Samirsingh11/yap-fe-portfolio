part of 'home_screen_bloc.dart';

class HomeScreenEvent {}

class HomeScreenNewPageEvent extends HomeScreenEvent {
  final int pageId;

  HomeScreenNewPageEvent({required this.pageId});
}

class HomeScreenQuestionAttemptedEvent extends HomeScreenEvent {
  final bool attempted;

  HomeScreenQuestionAttemptedEvent({required this.attempted});
}
