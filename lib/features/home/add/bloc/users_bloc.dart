import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:yap/features/home/add/model/suggested_user.dart';

part 'users_event.dart';
part 'users_state.dart';

class UsersBloc extends Bloc<UsersEvent, UsersState> {
  UsersBloc() : super(UserLoadedState(data: {})) {
    on<UserAddEvent>(_addData);
    on<UsersEventUserUpdate>(_onUpdate);
  }

  void _onUpdate(
    UsersEventUserUpdate event,
    Emitter<UsersState> emit,
  ) {
    final oldState = (state as UserLoadedState).data;

    if (oldState[event.userId] == null) {
      return;
    }

    SuggestedUser user = oldState[event.userId]!;

    user = user.copyWith(defaultInviteLink: event.defaultInviteLink);

    emit(UserLoadedState(data: {...oldState, event.userId: user}));
  }

  void _onInitialize(
    UserInitializeEvent event,
    Emitter<UsersState> emit,
  ) async {
    emit(UserLoadedState(data: {}));
  }

  void _addData(
    UserAddEvent event,
    Emitter<UsersState> emit,
  ) {
    final toUpdateData = event.data;
    final loadedState =
        Map<int, SuggestedUser>.from((state as UserLoadedState).data);

    toUpdateData.forEach((r) {
      loadedState[r.id] = r;
    });

    emit(UserLoadedState(data: loadedState));
  }
}
