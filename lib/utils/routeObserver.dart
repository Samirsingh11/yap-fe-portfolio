import 'package:flutter/material.dart';
import 'package:yap/features/auth/bloc/data_events_bloc.dart';
import 'package:yap/utils/generics.dart';
import 'package:yap/utils/globals.dart';

class RouteObserverService extends RouteObserver<PageRoute<dynamic>> {
  static final RouteObserverService instance = RouteObserverService();

  String currentRoute = '';

  @override
  void didPush(Route route, Route? previousRoute) {
    super.didPush(route, previousRoute);
    _updateCurrentRoute(route);
  }

  @override
  void didReplace({Route? newRoute, Route? oldRoute}) {
    super.didReplace(newRoute: newRoute, oldRoute: oldRoute);
    _updateCurrentRoute(newRoute);
  }

  @override
  void didPop(Route route, Route? previousRoute) {
    super.didPop(route, previousRoute);
    _updateCurrentRoute(previousRoute);
  }

  void _updateCurrentRoute(Route? route) {
    currentRoute = route?.settings?.name ?? 'unknown';
    Globals.dateEventBloc.add(DataEventsEventSendEvent(
        currentPageKey: currentRoute, eventOriginatedAt: getUtcCurrTime()));
  }
}
