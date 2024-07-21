import 'package:bloc/bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:yap/features/auth/model/user.dart';
import 'package:yap/features/home/profile/bloc/other_user_map_bloc.dart';
import 'package:yap/features/relations/models/friends_repository.dart';
import 'package:yap/features/relations/models/user_relations.dart';
import 'package:yap/utils/custom_bloc_observer.dart';

part 'other_user_event.dart';
part 'other_user_state.dart';

class OtherUserBloc extends Bloc<OtherUserEvent, OtherUserState> {
  final FriendsRepository _repo;

  OtherUserBloc(this._repo) : super(OtherUserStateInitial()) {
    on<OtherUserInitializeEvent>(_onInitialize);
  }

  void _onInitialize(
    OtherUserInitializeEvent event,
    Emitter<OtherUserState> emit,
  ) async {
    try {
      emit(OtherUserStateLoading());

      final int userId = event.userId;

      final UserRelations userRelation = await _repo.findOtherUser(id: userId);

      emit(OtherUserStateLoaded(user: userRelation));
    } catch (e) {
      handleError(e);
      emit(OtherUserStateFailed());
    }
  }
}
