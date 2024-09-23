import 'dart:typed_data';

import 'package:country_codes/country_codes.dart';
import 'package:flutter/material.dart';
import 'package:snapkit/snapkit.dart';
import 'package:version/version.dart';
import 'package:yap/features/auth/auth_repository.dart';
import 'package:yap/features/auth/bloc/auth_bloc.dart';
import 'package:yap/features/auth/bloc/data_events_bloc.dart';
import 'package:yap/features/auth/bloc/inventory_bloc.dart';
import 'package:yap/features/home/inbox/bloc/red_dot_inbox_bloc.dart';
import 'package:yap/features/home/profile/profile_repository.dart';

class Globals {
  const Globals._();

  static String? deviceId;

  static int? userId;

  static Version? appVersion;

  static int? lastAuthenticatedUserId;

  static String? fcmToken;

  static bool isAppInForeground = true;

  // static final RedDotInboxBloc redDotInboxBloc = RedDotInboxBloc();

  // static final InventoryBloc inventoryBloc =
  // InventoryBloc(ProductRepository.instance);

  // static final DataEventsBloc dateEventBloc = DataEventsBloc();

  // static final AuthBloc authBloc = AuthBloc(AuthRepository.instance);

  static final navigatorKey = GlobalKey<NavigatorState>();

  static final scaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();

  static BuildContext? getContext() => navigatorKey.currentContext;

  static DateTime? lastLocationFetchTime =
      DateTime.now().add(Duration(minutes: 5));

  static bool isMixPannelInitialized = false;

  static bool permissionHelperRunning = false;

  static bool notificationButomSheetOn = false;

  static VoidCallback editProductLocationCallBack = () {};

  static bool locationStrict = false;

  static CountryDetails? countryDetails;

  static DateTime? lastActivityFetchUtc;

  static DateTime? svLastActivityFetchUtc;

  static Snapkit? snapkit;

  static Map<int, Uint8List> inboxScreenShotcache = {};

  static bool localEventOn = false;
}
