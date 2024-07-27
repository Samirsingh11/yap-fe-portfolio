import 'package:bloc/bloc.dart';
import 'package:yap/features/home/profile/model/profile_suggestion.dart';
import 'package:yap/features/home/profile/profile_repository.dart';
import 'package:yap/utils/custom_bloc_observer.dart';
import 'package:yap/utils/paginated_model.dart';

part 'profile_recommendations_event.dart';
part 'profile_recommendations_state.dart';

class ProfileRecommendationsBloc
    extends Bloc<ProfileRecommendationsEvent, ProfileRecommendationsState> {
  final ProfileSuggestionRepository _repo;
  ProfileRecommendationsBloc(this._repo)
      : super(ProfileRecommendationsStateLoaded(data: {})) {
    on<ProfileRecommendationsEventLoad>(_init);
    on<ProfileRecommendationsEventCross>(_notShowingUntil);
  }

  void _notShowingUntil(ProfileRecommendationsEventCross event,
      Emitter<ProfileRecommendationsState> emit) async {
    try {
      final time = await _repo.hideSuggestion();
      final oldStateLoaded = (state as ProfileRecommendationsStateLoaded).data;
      emit(ProfileRecommendationsStateLoaded(data: {
        ...oldStateLoaded,
        event.userId: ProfileSuggestionResponse(
            maxResults: oldStateLoaded[event.userId]?.maxResults ?? 0,
            notShowingUntil: DateTime.fromMillisecondsSinceEpoch(time),
            results: oldStateLoaded[event.userId]?.results ??
                PaginationModel.empty(idGetter: (e) => e.id))
      }));
    } catch (e, s) {
      handleError(e, stackTrace: s, showSnackBar: true);
    }
  }

  void _init(ProfileRecommendationsEventLoad event,
      Emitter<ProfileRecommendationsState> emit) async {
    final int userId = event.userId;

    final oldStateLoaded = (state as ProfileRecommendationsStateLoaded).data;

    final ProfileSuggestionResponse? oldState =
        event.refresh == true ? null : oldStateLoaded[userId];

    if (oldState == null) {
      final result = await _repo.getProfileSuggestion(userId: userId);
      emit(ProfileRecommendationsStateLoaded(
          data: {...oldStateLoaded, userId: result}));
    } else {
      final result = await _repo.getProfileSuggestion(
          userId: userId, paginationKey: oldState.results.paginationKey);
      oldState.results.update(result.results);
      emit(ProfileRecommendationsStateLoaded(
          data: {...oldStateLoaded, userId: oldState}));
    }
  }
}
