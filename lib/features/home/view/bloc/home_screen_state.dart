part of 'home_screen_bloc.dart';

class HomeScreenState {}

class HomeScreenLoadedState extends HomeScreenState {
  final int pageIdx;
  final bool? questionsAttempted;

  HomeScreenLoadedState({required this.pageIdx, this.questionsAttempted});
}
