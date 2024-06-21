import 'package:flutter/material.dart';
import 'package:version/version.dart';

class Globals {
  const Globals._();

  static String? deviceId;

  static Version? appVersion;

  static String? lastAuthenticatedUserId;

  static bool isAppInForeground = true;

  static final navigatorKey = GlobalKey<NavigatorState>();

  static final scaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();

  static BuildContext get context => navigatorKey.currentContext!;
}
