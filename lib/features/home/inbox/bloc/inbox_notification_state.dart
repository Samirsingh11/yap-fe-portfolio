part of 'inbox_notification_bloc.dart';

abstract class InboxNotificationState {
  const InboxNotificationState();
}

class InboxNotificationInitial extends InboxNotificationState {
  const InboxNotificationInitial();
}

class InboxNotificationLoading extends InboxNotificationState {
  const InboxNotificationLoading();
}

class InboxNotificationLoaded extends InboxNotificationState {
  const InboxNotificationLoaded(this.notifications,
      {this.isFromLoadMoreError = false, this.count});

  final PaginationModel<InboxNotification> notifications;
  final int? count;
  final bool isFromLoadMoreError;
}

class InboxNotificationFailure extends InboxNotificationState {
  // temp arg for multiple InboxFailure events
  // ignore: unused_field
  final int _;

  InboxNotificationFailure() : _ = DateTime.now().millisecondsSinceEpoch;
}
