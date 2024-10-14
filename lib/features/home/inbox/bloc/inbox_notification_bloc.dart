import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yap/features/home/inbox/bloc/red_dot_inbox_bloc.dart';
import 'package:yap/features/home/inbox/inbox_repository.dart';
import 'package:yap/features/home/inbox/model/inbox_notification.dart';
import 'package:yap/utils/bloc_cache.dart';
import 'package:yap/utils/globals.dart';
import 'package:yap/utils/paginated_model.dart';

part 'inbox_notification_event.dart';
part 'inbox_notification_state.dart';

class InboxNotificationBloc
    extends Bloc<InboxNotificationEvent, InboxNotificationState> {
  final InboxRepository _repo;

  bool get hasUnseenNotifications =>
      state is InboxNotificationLoaded &&
      (state as InboxNotificationLoaded).notifications.data.any((e) => !e.seen);

  bool _isLoadingMore = false;

  InboxNotificationBloc(this._repo) : super(const InboxNotificationInitial()) {
    on<InboxNotificationInitialize>(_onInboxNotificationInitialize);
    on<InboxNotificationLoadMore>(_onInboxNotificationLoadMore);
    on<InboxNotificationUpdate>(_onInboxNotificationUpdate);
    on<InboxNotificationMarkRead>(_onInboxNotificationMarkRead);
  }

  void _onInboxNotificationInitialize(
    InboxNotificationInitialize event,
    Emitter<InboxNotificationState> emit,
  ) async {
    if (event.onlyIfInitialState && state is! InboxNotificationInitial) return;

    if (state is InboxNotificationLoading) return;

    final oldState = state;

    if (state is InboxNotificationInitial) {
      emit(const InboxNotificationLoading());
    }

    try {
      final inboxResponse = await _repo.getInboxNotification();

      // final cache = CustomCacheHandler.getFromCache(CacheKeys.inbox);
      // if (cache is List) {
      //   final inboxCache = cache.map((e) => Inbox.fromJson(e)).toList();
      //
      //   int? cacheStartIdx;
      //
      //   for (int inboxFromApiIdx = 0;
      //       inboxFromApiIdx < inboxResponse.data.length;
      //       inboxFromApiIdx++) {
      //     final inboxFromApi = inboxResponse.data[inboxFromApiIdx];
      //
      //     // check if cache has this inbox
      //     final cacheIdx = inboxCache.indexWhere(
      //       (e) => e.id == inboxFromApi.id,
      //     );
      //
      //     if (cacheIdx != -1) {
      //       cacheStartIdx = inboxFromApiIdx;
      //       break;
      //     }
      //   }
      //
      //   if (cacheStartIdx != null) {
      //     inboxResponse.data.removeRange(
      //       cacheStartIdx,
      //       inboxResponse.data.length,
      //     );
      //
      //     inboxResponse.addAll(inboxCache);
      //   }
      // }
      //
      // CustomCacheHandler.addToCache(
      //   CacheKeys.inbox,
      //   inboxResponse.data.map((e) => e.toJson()).toList(),
      // );

      if (inboxResponse.count != null) {
        BlocCache.getBloc<RedDotInboxBloc>().add(RedDotInboxEventUpdate(
            activity: inboxResponse.count!, replace: true));
      }

      if (oldState is InboxNotificationLoaded) {
        for (var ele in oldState.notifications.data) {
          oldState.notifications.updateItemWithId(ele.id,
              updater: (notif) => notif.copyWith(seen: true));
        }
        inboxResponse.notifData.update(oldState.notifications);
        emit(InboxNotificationLoaded(inboxResponse.notifData!));
      } else {
        emit(InboxNotificationLoaded(inboxResponse.notifData!));
      }
    } catch (e, s) {
      if (oldState is InboxNotificationLoaded) {
        emit(InboxNotificationLoaded(oldState.notifications));
      } else {
        emit(InboxNotificationFailure());
      }

      addError(e, s);
    }
  }

  void _onInboxNotificationLoadMore(
    InboxNotificationLoadMore event,
    Emitter<InboxNotificationState> emit,
  ) async {
    if (_isLoadingMore) return;

    _isLoadingMore = true;

    final oldState = state;

    try {
      final res = await _repo.getInboxNotification(
        paginationKey: event.currentInboxResponse.paginationKey,
      );

      // final cache = CustomCacheHandler.getFromCache(CacheKeys.inbox);
      // if (cache is List) {
      //   final inboxCache = cache.map((e) => Inbox.fromJson(e)).toList();
      //
      //   int? cacheStartIdx;
      //
      //   for (int inboxFromApiIdx = 0;
      //   inboxFromApiIdx < res.data.length;
      //   inboxFromApiIdx++) {
      //     final inboxFromApi = res.data[inboxFromApiIdx];
      //
      //     // check if cache has this inbox
      //     final cacheIdx = inboxCache.indexWhere(
      //           (e) => e.id == inboxFromApi.id,
      //     );
      //
      //     if (cacheIdx != -1) {
      //       cacheStartIdx = inboxFromApiIdx;
      //       break;
      //     }
      //   }
      //
      //   if (cacheStartIdx != null) {
      //     res.data.removeRange(
      //       cacheStartIdx,
      //       res.data.length,
      //     );
      //
      //     res.addAll(inboxCache);
      //   }
      // }
      //
      if (res.count != null) {
        BlocCache.getBloc<RedDotInboxBloc>()
            .add(RedDotInboxEventUpdate(activity: res.count!, replace: true));
      }

      final newRes = event.currentInboxResponse.update(res.notifData!);
      // final newRes = .update(event.currentInboxResponse);
      //
      // CustomCacheHandler.addToCache(
      //   CacheKeys.inbox,
      //   newRes.data.map((e) => e.toJson()).toList(),
      // );

      emit(InboxNotificationLoaded(newRes));
    } catch (e, s) {
      if (oldState is InboxNotificationLoaded) {
        emit(
          InboxNotificationLoaded(
            oldState.notifications,
            isFromLoadMoreError: true,
          ),
        );
      } else {
        emit(InboxNotificationFailure());
      }

      addError(e, s);
    }

    _isLoadingMore = false;
  }

  void _onInboxNotificationUpdate(
    InboxNotificationUpdate event,
    Emitter<InboxNotificationState> emit,
  ) {
    if (state is! InboxNotificationLoaded) return;

    final response = (state as InboxNotificationLoaded).notifications;

    final didUpdate = response.updateItemWithId(
      event.id,
      updater: (_) => event.updatedInbox,
    );

    if (didUpdate) emit(InboxNotificationLoaded(response));
  }

  void _onInboxNotificationMarkRead(
    InboxNotificationMarkRead event,
    Emitter<InboxNotificationState> emit,
  ) async {
    if (state is! InboxNotificationLoaded) return;

    final response = (state as InboxNotificationLoaded).notifications;

    final didUpdate = response.updateItemWithId(
      event.id,
      updater: (inbox) => inbox.copyWith(seen: true),
    );

    if (didUpdate) emit(InboxNotificationLoaded(response));

    try {
      await _repo.markReadNotification(event.id);

      // CustomCacheHandler.addToCache(
      //   CacheKeys.inbox,
      //   response.data.map((e) => e.toJson()).toList(),
      // );
    } catch (e, s) {
      final didUpdate = response.updateItemWithId(
        event.id,
        updater: (inbox) => inbox.copyWith(seen: false),
      );

      if (didUpdate) emit(InboxNotificationLoaded(response));
      addError(e, s);
    }
  }
}
