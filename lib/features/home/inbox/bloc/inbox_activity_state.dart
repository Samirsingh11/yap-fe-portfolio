part of 'inbox_activity_bloc.dart';

abstract class InboxActivityState {
  const InboxActivityState();
}

class InboxActivityInitial extends InboxActivityState {
  const InboxActivityInitial();
}

class InboxActivityLoading extends InboxActivityState {
  const InboxActivityLoading();
}

class InboxActivityLoaded extends InboxActivityState {
  const InboxActivityLoaded(this.activities,
      {this.isFromLoadMoreError = false, this.count});

  final PaginationModel<InboxActivity> activities;
  final int? count;
  final bool isFromLoadMoreError;
}

class InboxActivityFailure extends InboxActivityState {
  // temp arg for multiple InboxFailure events
  // ignore: unused_field
  final int _;

  InboxActivityFailure() : _ = DateTime.now().millisecondsSinceEpoch;
}
