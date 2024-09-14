import 'package:bloc/bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:yap/features/auth/model/user.dart';
import 'package:yap/features/relations/enum/relations_enum.dart';
import 'package:yap/features/relations/models/friends_repository.dart';
import 'package:yap/features/relations/models/user_relations.dart';
import 'package:yap/utils/constants.dart';

part 'other_user_map_event.dart';
part 'other_user_map_state.dart';

class OtherUserMapBloc extends Bloc<OtherUserMapEvent, OtherUserMapState> {
  final FriendsRepository _repo;
  OtherUserMapBloc(this._repo) : super(OtherUserMapLoadedState(userMap: {})) {
    on<OtherUserMapAddUserEvent>(_onAddUser);
    on<OtherUserMapEventUpdateUser>(_onUpdateUser);
  }

  void _onUpdateUser(
      OtherUserMapEventUpdateUser event, Emitter<OtherUserMapState> emit) {
    final oldState = (state as OtherUserMapLoadedState).userMap;

    UserRelations? user = oldState[event.userId];

    if (user == null || user.user == null) {
      return;
    }

    bool toUpdate = false;

    if (event.friendCount != null) {
      final oldFriendCount = user.user!.friendCount;

      user = user.copyWith(
          user: user.user!
              .copyWith(friendCount: oldFriendCount + event.friendCount!));

      toUpdate = true;
    }

    if (event.yapCount != null) {
      final oldYapCount = user.user!.yapCount;

      user = user.copyWith(
          user: user.user!.copyWith(yapCount: oldYapCount + event.yapCount!));

      toUpdate = true;
    }

    if (event.defaultInviteLink != null) {
      user = user.copyWith(
          user:
              user.user!.copyWith(defaultInviteLink: event.defaultInviteLink));

      toUpdate = true;
    }

    if (toUpdate) {
      emit(OtherUserMapLoadedState(userMap: {...oldState, event.userId: user}));
    }
  }

  void _onAddUser(
    OtherUserMapAddUserEvent event,
    Emitter<OtherUserMapState> emit,
  ) async {
    final oldState = (state as OtherUserMapLoadedState).userMap;

    final oldStateData = (state as OtherUserMapLoadedState).userMap;
    final getOldValues = event.forceTrue == true
        ? false
        : (oldStateData[event.userId] != null &&
                (DateTime.now().millisecondsSinceEpoch -
                        oldStateData[event.userId]!
                            .fetchedAt!
                            .millisecondsSinceEpoch) <
                    Constants.otherUserObjRefresh)
            ? oldStateData[event.userId]!.isFailed != true &&
                oldStateData[event.userId]!.isLoading != true
            : false;

    if (getOldValues) {
      return;
    }

    emit(OtherUserMapLoadedState(userMap: {
      ...oldState,
      event.userId: UserRelations(
        isLoading: true,
        isFailed: false,
        status: RelationsStatusEnum.none,
        fetchedAt: DateTime.now(),
      )
    }));

    try {
      final UserRelations user = await _repo.findOtherUser(id: event.userId);

      final newState = {
        ...oldState,
        event.userId: UserRelations(
            user: user.user,
            status: user.status,
            fetchedAt: DateTime.now(),
            isFailed: false,
            isLoading: false)
      };

      emit(OtherUserMapLoadedState(userMap: newState));
    } catch (e) {
      emit(OtherUserMapLoadedState(userMap: {
        ...oldState,
        event.userId: UserRelations(
          isFailed: true,
          isLoading: false,
          status: RelationsStatusEnum.none,
          fetchedAt: DateTime.now(),
        )
      }));
    }
  }
}
