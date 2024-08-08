import 'package:bloc/bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:yap/features/home/invite/models/invite_screen.dart';
import 'package:yap/features/home/invite/models/to_invite.dart';
import 'package:yap/services/contacts_service.dart';

part 'invite_event.dart';
part 'invite_state.dart';

class InviteBloc extends Bloc<InviteEvent, InviteState> {
  InviteBloc() : super(InviteStateInitial()) {
    on<InviteEventInitialize>(init);
    on<InviteEventUpdateInvite>(updateInvite);
  }

  void init(InviteEventInitialize event, Emitter<InviteState> emit) async {
    final List<YapContact> alreadyInvited = <YapContact>[];
    Map<int, int> alreadyInvitedMap = {};
    if (event.contact != null) {
      alreadyInvited.addAll(event.contact!);
    }
    if (event.numberId != null) {
      alreadyInvitedMap = {...alreadyInvitedMap, ...event.numberId!};
    }
    emit(InviteStateLoaded(
        lastLoadedAt: event.inviteScreenData != null ? DateTime.now() : null,
        inviteScreenData: event.inviteScreenData,
        toInviteScreenData: event.toInviteScreenData,
        alreadyInvited: alreadyInvited,
        alreadyInvitedMap: alreadyInvitedMap));
  }

  void updateInvite(
      InviteEventUpdateInvite event, Emitter<InviteState> emit) async {
    final oldState = state as InviteStateLoaded;

    emit(InviteStateLoaded(
        lastLoadedAt: oldState.lastLoadedAt,
        inviteScreenData: oldState.inviteScreenData,
        toInviteScreenData: oldState.toInviteScreenData,
        alreadyInvited: [...oldState.alreadyInvited, event.contact],
        alreadyInvitedMap: {...oldState.alreadyInvitedMap, event.numberId: 1}));
  }
}
