import 'package:bloc/bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:yap/features/auth/model/user.dart';

part 'other_user_map_event.dart';
part 'other_user_map_state.dart';

class OtherUserMapBloc extends Bloc<OtherUserMapEvent, OtherUserMapState> {
  OtherUserMapBloc() : super(OtherUserMapLoadedState(userMap: {})) {
    on<OtherUserMapAddUserEvent>(_onAddUser);
  }

  void _onAddUser(
    OtherUserMapAddUserEvent event,
    Emitter<OtherUserMapState> emit,
  ) async {
    final oldState = (state as OtherUserMapLoadedState).userMap;

    final newState = {...oldState, event.user.id: event.user};

    emit(OtherUserMapLoadedState(userMap: newState));
  }
}
