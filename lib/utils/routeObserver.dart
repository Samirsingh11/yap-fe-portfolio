import 'package:flutter/material.dart';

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
    if (route is PageRoute) {
      currentRoute = route.settings.name ?? 'unknown';
    } else {
      currentRoute = 'unknown';
    }
  }
}
