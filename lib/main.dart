import 'dart:convert';

import 'package:country_codes/country_codes.dart';
import 'package:dlibphonenumber/dlibphonenumber.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_notifications_handler/firebase_notifications_handler.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_branch_sdk/flutter_branch_sdk.dart';
import 'package:flutter_fgbg/flutter_fgbg.dart';
import 'package:flutter_libphonenumber/flutter_libphonenumber.dart';
import 'package:yap/features/auth/auth_repository.dart';
import 'package:yap/features/auth/bloc/auth_bloc.dart';
import 'package:yap/features/auth/bloc/data_events_bloc.dart';
import 'package:yap/features/auth/bloc/inventory_bloc.dart';
import 'package:yap/features/home/add/bloc/users_bloc.dart';
import 'package:yap/features/home/inbox/bloc/inbox_activity_bloc.dart';
import 'package:yap/features/home/inbox/bloc/inbox_notification_bloc.dart';
import 'package:yap/features/home/inbox/bloc/red_dot_inbox_bloc.dart';
import 'package:yap/features/home/invite/bloc/invite_bloc.dart';
import 'package:yap/features/home/profile/bloc/all_drips_bloc.dart';
import 'package:yap/features/home/profile/bloc/other_user_map_bloc.dart';
import 'package:yap/features/home/profile/bloc/product_details_bloc.dart';
import 'package:yap/features/home/profile/profile_repository.dart';
import 'package:yap/features/home/view/bloc/home_screen_bloc.dart';
import 'package:yap/features/onboarding/bloc/onboarding_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:yap/features/onboarding/onboarding_repository.dart';
import 'package:yap/features/relations/bloc/relations_bloc.dart';
import 'package:yap/features/relations/models/friends_repository.dart';
import 'package:yap/firebase_options.dart';
import 'package:yap/main.reflectable.dart';
import 'package:yap/services/encryption_service.dart';
import 'package:yap/services/hive_storage.dart';
import 'package:yap/services/local_storage.dart';
import 'package:yap/services/purchase_service.dart';
import 'package:yap/theme/app_theme.dart';
import 'package:yap/utils/base_repository.dart';
import 'package:yap/utils/bloc_cache.dart';
import 'package:yap/utils/custom_bloc_observer.dart';
import 'package:yap/utils/generics.dart';
import 'package:yap/utils/globals.dart';
import 'package:yap/utils/logger.dart';
import 'package:yap/utils/routeObserver.dart';
import 'package:yap/utils/route_generator.dart';
import 'package:yap/widgets/bottom_sheet/bloc/bottom_sheet_bloc.dart';
import 'package:yap/widgets/custom_cached_network_image.dart';

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await setupFlutterNotifications();
  showFlutterNotification(message);
}

late AndroidNotificationChannel channel;
bool isFlutterLocalNotificationsInitialized = false;

Future<void> setupFlutterNotifications() async {
  if (isFlutterLocalNotificationsInitialized) {
    return;
  }
  channel = const AndroidNotificationChannel(
    'high_importance_channel', // id
    'High Importance Notifications', // title
    description:
        'This channel is used for important notifications.', // description
    importance: Importance.high,
  );

  final flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

  /// Create an Android Notification Channel.
  ///
  /// We use this channel in the `AndroidManifest.xml` file to override the
  /// default FCM channel to enable heads up notifications.
  await flutterLocalNotificationsPlugin
      .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>()
      ?.createNotificationChannel(channel);

  /// Update the iOS foreground notification presentation options to allow
  /// heads up notifications.
  await FirebaseMessaging.instance.setForegroundNotificationPresentationOptions(
    alert: true,
    badge: true,
    sound: true,
  );
  isFlutterLocalNotificationsInitialized = true;
}

void showFlutterNotification(RemoteMessage message) {
  RemoteNotification? notification = message.notification;
  AndroidNotification? android = message.notification?.android;
  // print('message_recieved: ${message.data}');
  notificationDataHandler(message.data);

  if (notification != null && android != null && !kIsWeb) {
    FlutterLocalNotificationsPlugin().show(
      notification.hashCode,
      notification.title,
      notification.body,
      NotificationDetails(
        android: AndroidNotificationDetails(
          channel.id,
          channel.name,
          channelDescription: channel.description,
          // TODO add a proper drawable resource to android, for now using
          //      one that already exists in example app.
          icon: 'launch_background',
        ),
      ),
    );
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Future.wait([
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
    ]),
    HiveStorage.initialize(),
    LocalStorage.initialize(),
  ]);

  Bloc.observer = CustomBlocObserver();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  if (!kIsWeb) {
    await setupFlutterNotifications();
  }

  final InventoryBloc purchaseBloc = Globals.inventoryBloc;
  PurchaseService.instance.setPurchaseBloc(purchaseBloc);
  await PurchaseService.instance.initialize();

  await FlutterBranchSdk.init(enableLogging: false, disableTracking: false);
  WidgetsFlutterBinding.ensureInitialized();
  // FlutterBranchSdk.validateSDKIntegration();

  runApp(_MainApp(
    purchaseBloc: purchaseBloc,
  ));
}

class _MainApp extends StatefulWidget {
  final InventoryBloc purchaseBloc;
  const _MainApp({required this.purchaseBloc});

  @override
  State<_MainApp> createState() => _MainAppState();
}

class _MainAppState extends State<_MainApp> {
  @override
  void initState() {
    CustomCachedNetworkImage.initializeLogLevel();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: FGBGNotifier(
        onEvent: (event) async {
          Globals.isAppInForeground = event == FGBGType.foreground;
          Globals.dateEventBloc.add(DataEventsEventSendEvent(
              currentPageKey: RouteObserverService.instance.currentRoute,
              eventOriginatedAt: getUtcCurrTime()));
          if (event == FGBGType.foreground) {
            if (Globals.countryDetails == null) {
              await CountryCodes.init();
              Globals.countryDetails = CountryCodes.detailsForLocale();
            }
            await allPermissionHandler(context);
          }
          log<_MainApp>(msg: 'App is now in ${event.name}!');
        },
        child: MultiBlocProvider(
            providers: [
              BlocProvider<BottomSheetBloc>(
                create: (_) => BottomSheetBloc(),
              ),
              BlocProvider(
                create: (_) => Globals.authBloc,
              ),
              BlocProvider(
                create: (_) => OnboardingBloc(),
              ),
              BlocProvider(
                create: (_) => RelationsBloc(),
              ),
              BlocProvider(
                create: (_) => UsersBloc(),
              ),
              BlocProvider(
                create: (_) => InviteBloc(),
              ),
              BlocProvider(
                create: (_) => OtherUserMapBloc(FriendsRepository.instance),
              ),
              BlocProvider(
                create: (_) => HomeScreenBloc(),
              ),
              BlocProvider(
                create: (_) => widget.purchaseBloc,
              ),
              BlocProvider(
                create: (_) => Globals.redDotInboxBloc,
              ),
              BlocProvider(
                create: (_) => Globals.dateEventBloc,
              ),
              BlocProvider(
                  create: (_) =>
                      ProductDetailsBloc(ProductRepository.instance)),
              BlocProvider(
                  create: (_) => AllDripsBloc(ProfileRepositoryImpl.instance))
            ],
            child: ScreenUtilInit(
              designSize: const Size(360, 800),
              minTextAdapt: true,
              splitScreenMode: true,
              ensureScreenSize: true,
              // fontSizeResolver: (fontSize, instance) {
              //   final scaleWidth = instance.scaleWidth.clamp(1, 1.3);
              //   return (fontSize * scaleWidth).round().toDouble();
              // },
              builder: (context, _) => MaterialApp(
                debugShowCheckedModeBanner: false,
                initialRoute: RouteGenerator.initialRoute,
                onGenerateRoute: RouteGenerator.onGenerateRoute,
                themeMode: ThemeMode.light,
                theme: AppTheme.lightTheme,
                darkTheme: AppTheme.darkTheme,
                navigatorKey: Globals.navigatorKey,
                scaffoldMessengerKey: Globals.scaffoldMessengerKey,
                navigatorObservers: [RouteObserverService.instance],
              ),
            )),
      ),
    );
  }
}
