import 'package:flutter/material.dart';
import 'package:yap/features/auth/bloc/data_events_bloc.dart';
import 'package:yap/features/splash/view/permission_settings_screen.dart';
import 'package:yap/features/splash/view/splash_screen.dart';
import 'package:yap/utils/generics.dart';
import 'package:yap/utils/globals.dart';

class RouteObserverService extends RouteObserver<PageRoute<dynamic>> {
  static final RouteObserverService instance = RouteObserverService();

  String currentRoute = '';
  List<String> pagesToPreventDuplicate = [
    SplashScreen.id,
    PermissionSettingsScreen.id
  ];

  @override
  void didPush(Route route, Route? previousRoute) {
    if (_shouldPreventNavigation(previousRoute, route)) {
      _updateCurrentRoute(previousRoute);
      return;
    }
    super.didPush(route, previousRoute);
    _updateCurrentRoute(route);
  }

  @override
  void didReplace({Route? newRoute, Route? oldRoute}) {
    if (_shouldPreventNavigation(oldRoute, newRoute)) {
      _updateCurrentRoute(oldRoute);
      return;
    }
    super.didReplace(newRoute: newRoute, oldRoute: oldRoute);
    _updateCurrentRoute(newRoute);
  }

  @override
  void didPop(Route route, Route? previousRoute) {
    super.didPop(route, previousRoute);
    _updateCurrentRoute(previousRoute);
  }

  bool _shouldPreventNavigation(Route? oldRoute, Route? route) {
    bool canOnlyPushSplash = false;
    if (oldRoute?.settings?.name == PermissionSettingsScreen.id) {
      canOnlyPushSplash = true;
    }
    if (canOnlyPushSplash == true && route?.settings?.name != SplashScreen.id) {
      return false;
    }
    String? routeName = route?.settings?.name;
    return pagesToPreventDuplicate.contains(routeName) &&
        routeName == currentRoute;
  }

  void _updateCurrentRoute(Route? route) {
    currentRoute = route?.settings?.name ?? 'unknown';
    Globals.dateEventBloc.add(DataEventsEventSendEvent(
        currentPageKey: currentRoute, eventOriginatedAt: getUtcCurrTime()));
  }
}
