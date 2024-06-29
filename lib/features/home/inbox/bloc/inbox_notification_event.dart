part of 'inbox_notification_bloc.dart';

abstract class InboxNotificationEvent {
  const InboxNotificationEvent();
}

class InboxNotificationInitialize extends InboxNotificationEvent {
  final bool onlyIfInitialState;

  const InboxNotificationInitialize({
    this.onlyIfInitialState = false,
  });
}

class InboxNotificationLoadMore extends InboxNotificationEvent {
  final PaginationModel<InboxNotification> currentInboxResponse;

  const InboxNotificationLoadMore(this.currentInboxResponse);
}

class InboxNotificationUpdate extends InboxNotificationEvent {
  final String id;
  final InboxNotification updatedInbox;

  const InboxNotificationUpdate({
    required this.id,
    required this.updatedInbox,
  });
}

class InboxNotificationMarkRead extends InboxNotificationEvent {
  final String id;

  const InboxNotificationMarkRead(this.id);
}
