import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yap/features/home/inbox/bloc/red_dot_inbox_bloc.dart';
import 'package:yap/features/home/inbox/inbox_repository.dart';
import 'package:yap/features/home/inbox/model/inbox_activity.dart';
import 'package:yap/utils/bloc_cache.dart';
import 'package:yap/utils/globals.dart';
import 'package:yap/utils/paginated_model.dart';

part 'inbox_activity_event.dart';
part 'inbox_activity_state.dart';

class InboxActivityBloc extends Bloc<InboxActivityEvent, InboxActivityState> {
  final InboxRepository _repo;

  bool get hasUnseenActivities =>
      state is InboxActivityLoaded &&
      (state as InboxActivityLoaded).activities.data.any((e) => !e.seen);

  bool _isLoadingMore = false;

  InboxActivityBloc(
    this._repo,
  ) : super(const InboxActivityInitial()) {
    on<InboxActivityInitialize>(_onInboxActivityInitialize);
    on<InboxActivityLoadMore>(_onInboxActivityLoadMore);
    on<InboxActivityUpdate>(_onInboxActivityUpdate);
    on<InboxActivityMarkRead>(_onInboxActivityMarkRead);
    on<InboxActivityAddFirstLetter>(_onInboxActivityAddFirstLetter);
  }

  void _onInboxActivityInitialize(
    InboxActivityInitialize event,
    Emitter<InboxActivityState> emit,
  ) async {
    if (state is InboxActivityLoading) return;

    final oldState = state;

    if (state is InboxActivityInitial) emit(const InboxActivityLoading());

    try {
      final inboxResponse = await _repo.getInboxActivity();

      if (inboxResponse.count != null) {
        BlocCache.getBloc<RedDotInboxBloc>().add(
            RedDotInboxEventUpdate(inbox: inboxResponse.count!, replace: true));
      }

      if (oldState is InboxActivityLoaded) {
        oldState.activities.update(inboxResponse.activityData!);
      }

      emit(InboxActivityLoaded(inboxResponse.activityData!));
    } catch (e, s) {
      if (oldState is InboxActivityLoaded) {
        emit(InboxActivityLoaded(oldState.activities));
      } else {
        emit(InboxActivityFailure());
      }

      addError(e, s);
    }
  }

  void _onInboxActivityLoadMore(
    InboxActivityLoadMore event,
    Emitter<InboxActivityState> emit,
  ) async {
    if (_isLoadingMore) return;

    _isLoadingMore = true;

    final oldState = state;

    try {
      final res = await _repo.getInboxActivity(
        paginationKey: event.currentInboxResponse.paginationKey,
      );

      final newRes = event.currentInboxResponse.update(res.activityData!);

      if (res.count != null) {
        BlocCache.getBloc<RedDotInboxBloc>()
            .add(RedDotInboxEventUpdate(inbox: res.count!, replace: true));
      }

      emit(
        InboxActivityLoaded(newRes),
      );
    } catch (e, s) {
      if (oldState is InboxActivityLoaded) {
        emit(InboxActivityLoaded(oldState.activities,
            isFromLoadMoreError: true));
      } else {
        emit(InboxActivityFailure());
      }

      addError(e, s);
    }

    _isLoadingMore = false;
  }

  void _onInboxActivityUpdate(
    InboxActivityUpdate event,
    Emitter<InboxActivityState> emit,
  ) {
    if (state is! InboxActivityLoaded) return;

    final response = (state as InboxActivityLoaded).activities;

    final didUpdate = response.updateItemWithId(
      event.id,
      updater: (_) => event.updatedInbox,
    );

    if (didUpdate) emit(InboxActivityLoaded(response));
  }

  void _onInboxActivityMarkRead(
    InboxActivityMarkRead event,
    Emitter<InboxActivityState> emit,
  ) async {
    if (state is! InboxActivityLoaded) return;

    final response = (state as InboxActivityLoaded).activities;

    final didUpdate = response.updateItemWithId(
      event.id,
      updater: (inbox) => inbox.copyWith(seen: true),
    );

    if (didUpdate) emit(InboxActivityLoaded(response));

    try {
      await _repo.markReadActivity(event.id);

      // CustomCacheHandler.addToCache(
      //   CacheKeys.inbox,
      //   response.data.map((e) => e.toJson()).toList(),
      // );
    } catch (e, s) {
      final didUpdate = response.updateItemWithId(
        event.id,
        updater: (inbox) => inbox.copyWith(seen: false),
      );

      if (didUpdate) emit(InboxActivityLoaded(response));
      addError(e, s);
    }
  }

  void _onInboxActivityAddFirstLetter(
    InboxActivityAddFirstLetter event,
    Emitter<InboxActivityState> emit,
  ) async {
    if (state is! InboxActivityLoaded) return;

    try {
      final response = (state as InboxActivityLoaded).activities;
      // final didUpdate = response.updateItemWithId(
      //   event.id,
      //   updater: (inbox) => inbox.copyWith(
      //     isHintRevealed: true,
      //     attempter: inbox.attempter.copyWith(firstName: event.firstLetter),
      //   ),
      // );
      //
      // if (didUpdate) {
      //   CustomCacheHandler.addToCache(
      //     CacheKeys.inbox,
      //     response.data.map((e) => e.toJson()).toList(),
      //   );
      emit(InboxActivityLoaded(response));
      // }
    } catch (e, s) {
      addError(e, s);
    }
  }
}
