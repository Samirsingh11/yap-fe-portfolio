import 'package:flutter/material.dart';

class Globals {
  const Globals._();

  static bool isAppInForeground = true;

  static final navigatorKey = GlobalKey<NavigatorState>();

  static final scaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();

  static BuildContext get context => navigatorKey.currentContext!;
}
