part of 'data_events_bloc.dart';

class DataEventsEvent {}

class DataEventsEventSendEvent extends DataEventsEvent {
  final String currentPageKey;
  final DateTime eventOriginatedAt;
  Map<dynamic, dynamic>? meta;

  DataEventsEventSendEvent(
      {required this.currentPageKey,
      required this.eventOriginatedAt,
      this.meta});
}
