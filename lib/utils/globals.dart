import 'dart:typed_data';

import 'package:country_codes/country_codes.dart';
import 'package:facebook_app_events/facebook_app_events.dart';
import 'package:flutter/material.dart';
import 'package:snapkit/snapkit.dart';
import 'package:version/version.dart';

import 'package:mixpanel_flutter/mixpanel_flutter.dart';

class NotifiPageData {
  final String pageName;
  final int? pageId;

  const NotifiPageData({
    required this.pageName,
    this.pageId,
  });
}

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

  static Mixpanel? mixpannel;

  static bool homeScreenInit = false;

  static NotifiPageData? notifsPageDataPending;

  static DateTime? switchPageAnimationStart;

  static DateTime? multipleSwitchesTimeCheck;

  static int? currQuestionIndex = 0;

  static int? inboxInitPage = 0;

  static FacebookAppEvents? facebookAppEventsClient;

  static bool? appTrackingTransparency;

  static int consecutiveSkip = 0;

  static int maxToolTipShownTimes = 0;

  static bool currentCopy = false;
}
