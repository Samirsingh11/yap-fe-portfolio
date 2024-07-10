import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:yap/features/home/add/model/suggested_user.dart';
import 'package:yap/features/onboarding_suggestion/model/onBoarding_user_model.dart';
import 'package:yap/services/hive_storage.dart';

part 'onboarding_suggestions_event.dart';
part 'onboarding_suggestions_state.dart';

class OnboardingSuggestionsBloc
    extends Bloc<OnboardingSuggestionsEvent, OnboardingSuggestionsState> {
  OnboardingSuggestionsBloc() : super(OnboardingSuggestionsInitial()) {
    on<OnboardingSuggestionInitialize>(_onInitialize);
    on<OnboardingSuggestionLoaded>(_setData);
  }

  void _onInitialize(
    OnboardingSuggestionInitialize event,
    Emitter<OnboardingSuggestionsState> emit,
  ) async {}

  void _setData(
    OnboardingSuggestionLoaded event,
    Emitter<OnboardingSuggestionsState> emit,
  ) async {
    final eventData = event.data;

    // cache data
    emit(OnboardingSuggestionsLoaded(data: eventData));
  }
}
