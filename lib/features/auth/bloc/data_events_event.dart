part of 'data_events_bloc.dart';

class DataEventsEvent {}

class DataEventsEventSendEvent extends DataEventsEvent {
  final String currentPageKey;
  final DateTime eventOriginatedAt;

  DataEventsEventSendEvent(
      {required this.currentPageKey, required this.eventOriginatedAt});
}
