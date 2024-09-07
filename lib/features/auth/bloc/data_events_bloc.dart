import 'package:bloc/bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:yap/features/auth/auth_repository.dart';
import 'package:yap/services/location_service.dart';
import 'package:yap/utils/constants.dart';
import 'package:yap/utils/custom_bloc_observer.dart';
import 'package:yap/utils/generics.dart';
import 'package:yap/utils/globals.dart';

part 'data_events_event.dart';
part 'data_events_state.dart';

class DataEventsBloc extends Bloc<DataEventsEvent, DataEventsState> {
  DataEventsBloc() : super(DataEventsState()) {
    on<DataEventsEventSendEvent>(_onEvent);
  }

  void _onEvent(
      DataEventsEventSendEvent event, Emitter<DataEventsState> emit) async {
    Map<dynamic, dynamic> meta = {};
    if (Globals.lastLocationFetchTime == null ||
        (Globals.lastLocationFetchTime!
                .difference(getUtcCurrTime())
                .inMinutes >=
            5)) {
      try {
        if (Globals.permissionHelperRunning == false) {
          await LocationService.updateCurrentLocation();
        }
      } catch (e, s) {
        handleError(e, stackTrace: s);
      }
    }
    meta = {...meta, ...(event.meta ?? {})};
    meta['isAppInForeground'] = Globals.isAppInForeground;
    meta['social_apps'] = Constants.socialShareData;
    await AuthRepository.instance.updateEvent(
      currentPage: event.currentPageKey,
      eventTIme: event.eventOriginatedAt,
      meta: meta,
    );
  }
}
