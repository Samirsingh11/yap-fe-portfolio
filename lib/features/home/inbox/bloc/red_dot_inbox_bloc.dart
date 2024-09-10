import 'package:bloc/bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:yap/features/home/inbox/inbox_repository.dart';
import 'package:yap/features/home/inbox/model/drip_count.dart';

part 'red_dot_inbox_event.dart';
part 'red_dot_inbox_state.dart';

class RedDotInboxBloc extends Bloc<RedDotInboxEvent, RedDotInboxState> {
  RedDotInboxBloc() : super(RedDotInboxStateInitial()) {
    on<RedDotInboxEventIntialise>(_init);
    on<RedDotInboxEventUpdate>(_onUpdate);
  }

  void _init(
      RedDotInboxEventIntialise event, Emitter<RedDotInboxState> emit) async {
    final data = await InboxRepositoryImpl.instance.dripCount();

    emit(RedDotInboxStateLoaded(data: data));
  }

  void _onUpdate(
      RedDotInboxEventUpdate event, Emitter<RedDotInboxState> emit) async {
    if (state is RedDotInboxStateLoaded) {
      DripCount oldState = (state as RedDotInboxStateLoaded).data;
      if (event.addFriendScreenRedDot != null) {
        oldState = oldState.copyWith(
            addFriendScreenRedDot: event.addFriendScreenRedDot);
      }
      if (event.inbox != null) {
        oldState = oldState.copyWith(
            inbox: event.replace == true
                ? event.inbox!
                : oldState.inbox + event.inbox!);
      }
      if (event.activity != null) {
        oldState = oldState.copyWith(
            activity: event.replace == true
                ? event.activity!
                : oldState.activity + event.activity!);
      }

      emit(RedDotInboxStateLoaded(data: oldState));
    }
  }
}
