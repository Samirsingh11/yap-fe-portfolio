import 'package:flutter/material.dart';
import 'package:version/version.dart';
import 'package:yap/features/home/inbox/bloc/red_dot_inbox_bloc.dart';

class Globals {
  const Globals._();

  static String? deviceId;

  static int? userId;

  static Version? appVersion;

  static int? lastAuthenticatedUserId;

  static String? fcmToken;

  static bool isAppInForeground = true;

  static final RedDotInboxBloc redDotInboxBloc = RedDotInboxBloc();

  static final navigatorKey = GlobalKey<NavigatorState>();

  static final scaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();

  static BuildContext? getContext() => navigatorKey.currentContext;
}
