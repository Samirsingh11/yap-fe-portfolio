part of 'inbox_activity_bloc.dart';

abstract class InboxActivityEvent {
  const InboxActivityEvent();
}

class InboxActivityInitialize extends InboxActivityEvent {
  final bool onlyIfInitialState;
  final bool? firstInit;

  const InboxActivityInitialize(
      {this.onlyIfInitialState = false, this.firstInit});
}

class InboxActivityLoadMore extends InboxActivityEvent {
  final PaginationModel<InboxActivity> currentInboxResponse;

  const InboxActivityLoadMore(this.currentInboxResponse);
}

class InboxActivityUpdate extends InboxActivityEvent {
  final int id;
  final InboxActivity updatedInbox;

  const InboxActivityUpdate({
    required this.id,
    required this.updatedInbox,
  });
}

class InboxActivityMarkRead extends InboxActivityEvent {
  final int id;

  const InboxActivityMarkRead(this.id);
}

class InboxActivityAddFirstLetter extends InboxActivityEvent {
  final int id;
  final String firstLetter;

  const InboxActivityAddFirstLetter(this.id, this.firstLetter);
}

// class InboxAddRevealedAttempter extends InboxEvent {
//   final String id;
//   final User revealedUser;
//
//   const InboxAddRevealedAttempter(this.id, this.revealedUser);
// }
