import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:country_codes/country_codes.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:firebase_notifications_handler/firebase_notifications_handler.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:path/path.dart' as path;
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'dart:ui' as ui;

import 'package:intl/intl.dart';
import 'package:timeago/timeago.dart' as timeago;
import 'package:url_launcher/url_launcher.dart';
import 'package:yap/features/auth/auth_repository.dart';
import 'package:yap/features/auth/bloc/auth_bloc.dart';
import 'package:yap/features/auth/bloc/data_events_bloc.dart';
import 'package:yap/features/auth/bloc/inventory_bloc.dart';
import 'package:yap/features/auth/enum/question_flow.dart';
import 'package:yap/features/home/add/view/add_friend_screen.dart';
import 'package:yap/features/home/inbox/bloc/inbox_activity_bloc.dart';
import 'package:yap/features/home/inbox/bloc/inbox_notification_bloc.dart';
import 'package:yap/features/home/inbox/bloc/red_dot_inbox_bloc.dart';
import 'package:yap/features/home/inbox/inbox_repository.dart';
import 'package:yap/features/home/inbox/view/inbox_screen.dart';
import 'package:yap/features/home/inbox/widgets/inbox_you_question.dart';
import 'package:yap/features/home/invite/invite_screen.dart';
import 'package:yap/features/home/profile/view/edit_profile_screen.dart';
import 'package:yap/features/home/profile/view/profile_screen.dart';
import 'package:yap/features/home/questions/view/questions_screen.dart';
import 'package:yap/features/home/settings/view/settings_screen.dart';
import 'package:yap/features/home/view/home_screen.dart';
import 'package:yap/features/sign_up/bloc/sign_up_bloc.dart';
import 'package:yap/features/sign_up/view/add_gender_screen.dart';
import 'package:yap/features/sign_up/view/add_name_screen.dart';
import 'package:yap/features/sign_up/view/add_profile_pic.dart';
import 'package:yap/features/splash/view/permission_settings_screen.dart';
import 'package:yap/features/splash/view/splash_screen.dart';
import 'package:yap/services/contacts_service.dart';
import 'package:yap/services/hive_storage.dart';
import 'package:yap/services/location_service.dart';
import 'package:yap/theme/theme_extensions.dart';
import 'package:yap/utils/bloc_cache.dart';
import 'package:yap/utils/custom_bloc_observer.dart';
import 'package:yap/utils/custom_buttom_sheet.dart';
import 'package:yap/utils/enums/notif_page_name_enum.dart';
import 'package:yap/utils/globals.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;
import 'package:yap/utils/routeObserver.dart';
import 'package:yap/widgets/centered_tab_bar.dart';
import 'package:yap/widgets/custom_button.dart';
import 'package:yap/widgets/custom_snack_bar.dart';
import 'package:yap/utils/base_repository.dart';
import 'package:yap/widgets/image_handler.dart';
import 'dart:math';

import 'constants.dart';

class LocalEvents with BaseRepository {
  const LocalEvents._();

  static const instance = LocalEvents._();
  void callRouteEveryMinute() {
    try {
      if (!Globals.localEventOn) {
        Globals.localEventOn = true;
        Timer.periodic(Duration(minutes: Constants.eventsGapMinutes),
            (Timer timer) {
          Globals.localEventOn = true;
          BlocCache.getBloc<DataEventsBloc>().add(DataEventsEventSendEvent(
              currentPageKey: RouteObserverService.instance.currentRoute,
              eventOriginatedAt: getUtcCurrTime()));
        });
      }
    } catch (_) {}
  }
}

bool isNullOrBlank(String? data) => data?.trim().isEmpty ?? true;

bool checkStringContainsAlphanumerics(
  String data, {
  List<String>? allowedCharacters,
}) {
  final list = data.toLowerCase().split('');
  return list.every((e) {
    if (int.tryParse(e) != null) return true;

    final ascii = e.codeUnitAt(0);
    if (ascii >= 97 && ascii <= 122) return true;

    if (allowedCharacters != null) return allowedCharacters.contains(e);

    return false;
  });
}

Future<File> imageFromWidget(BuildContext context, Widget widget,
    {required String fileName}) async {
  // Create a RenderRepaintBoundary to capture the widget
  final RenderRepaintBoundary boundary = RenderRepaintBoundary();

  // Create a new widget with a RepaintBoundary
  final repaintBoundaryWidget = RepaintBoundary(
    child: SizedBox(
      width: 300, // Adjust width as needed
      height: 300, // Adjust height as needed
      child: widget,
    ),
  );

  // Build the widget tree
  final result = Container(
    child: repaintBoundaryWidget,
  );

  // Render the boundary to an image
  final ui.Image image =
      await boundary.toImage(pixelRatio: 3.0); // Adjust pixel ratio as needed

  // Convert the image to a PNG byte array
  final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
  final bytes = byteData!.buffer.asUint8List();

  // Get the directory for saving the image
  final directory = await getTemporaryDirectory();
  final file = File('${directory.path}/$fileName');

  // Write the bytes to a file
  await file.writeAsBytes(bytes);

  return file;
}

// Future<File> imageFromWidget(
//   BuildContext context,
//   Widget widget, {
//   String? fileName,
// }) async {
//   final u8intList = await ScreenshotController().captureFromWidget(
//     context: context,
//     pixelRatio: 11,
//     widget,
//   );

//   final tempDir = await getApplicationDocumentsDirectory();
//   final imgPath = path.join(
//     tempDir.path,
//     fileName ?? 'temp${DateTime.now().microsecondsSinceEpoch}.png',
//   );

//   return await File(imgPath).writeAsBytes(u8intList);
// }

Color colorFromHex(String hexString) {
  final buffer = StringBuffer();
  if (hexString.length == 6 || hexString.length == 7) buffer.write('ff');
  buffer.write(hexString.replaceFirst('#', ''));
  return Color(int.parse(buffer.toString(), radix: 16));
}

Color? colorFromHexOrNull(String? hexString) {
  if (hexString == null) {
    return null;
  }
  final buffer = StringBuffer();
  if (hexString.length == 6 || hexString.length == 7) buffer.write('ff');
  buffer.write(hexString.replaceFirst('#', ''));
  return Color(int.parse(buffer.toString(), radix: 16));
}

String colorToHex(Color color) => '#${color.value.toRadixString(16)}';

String? colorToHexOrNull(Color? color) =>
    color != null ? '#${color!.value.toRadixString(16)}' : null;

String convertCamelCaseToSnakeCase(String data) {
  final res = data.replaceAllMapped(
    RegExp(r'[A-Z]'),
    (match) => '_${match.group(0)}',
  );

  return res.toLowerCase();
}

Future<String> storeFileInTempDirectory(File file) async {
  try {
    final tempDir = await getTemporaryDirectory();
    final tempPath = tempDir.path;

    final fileName = file.uri.pathSegments.last;
    final tempFile = File('$tempPath/$fileName');

    await file.copy(tempFile.path);
    return tempFile.path;
  } catch (e) {
    throw Exception('Error storing file in temporary directory: $e');
  }
}

Map<String, dynamic> decodeJWT(String token) {
  final parts = token.split('.');

  final payloadBase64 = parts[1];
  final normalizedPayload = base64.normalize(payloadBase64);
  final payloadString = utf8.decode(base64.decode(normalizedPayload));
  final decodedPayload = jsonDecode(payloadString);
  return decodedPayload;
}

Future<int> getAndroidDeviceSdkVersion() async {
  final deviceInfoPlugin = DeviceInfoPlugin();
  final androidInfo = await deviceInfoPlugin.androidInfo;
  return androidInfo.version.sdkInt;
}

Future<bool> requestPhotosPermission({
  bool openAppSettingsIfRequired = true,
}) async {
  Permission permission;

  if (Platform.isAndroid) {
    final androidSdkVersion = await getAndroidDeviceSdkVersion();
    if (androidSdkVersion >= 33) {
      permission = Permission.photos;
    } else {
      permission = Permission.storage;
    }
  } else {
    permission = Permission.photos;
  }

  return await handlePermission(
    permission,
    openAppSettingsIfRequired: openAppSettingsIfRequired,
  );
}

Future<String?> initializeFcmToken() async {
  try {
    Globals.fcmToken ??=
        await FirebaseNotificationsHandler.initializeFcmToken();

    await AuthRepository.instance.updateFcmToken(fcmToken: Globals.fcmToken);

    return Globals.fcmToken;
  } catch (e, s) {
    handleError(
      e,
      stackTrace: s,
      id: 'initializeFcmToken',
      showSnackBar: false,
    );
  }

  return null;
}

Future<bool> handlePermission(Permission permission,
    {bool openAppSettingsIfRequired = true}) async {
  try {
    if (Platform.isIOS) {
      final currStatus = await permission.status;

      if (currStatus.isPermanentlyDenied) {
        if (openAppSettingsIfRequired) {
          openAppSettings();
        }
        return false;
      } else {
        final status = await permission.request();
        if (status.isLimited) return true;
        if (!status.isGranted) return false;
      }
    } else if (Platform.isAndroid) {
      final shouldShow = await permission.shouldShowRequestRationale;
      final status = await permission.request();

      if (status.isPermanentlyDenied && !shouldShow) {
        if (openAppSettingsIfRequired) {
          openAppSettings();
        }
        return false;
      }

      if (status.isLimited) return true;
      if (!status.isGranted) return false;
    }

    return true;
  } catch (e, s) {
    handleError(
      e,
      stackTrace: s,
      id: 'handlePermission',
      showSnackBar: false,
    );
    return false;
  }
}

void notificationDataHandler(Map<String, dynamic> data, {bool? notifClicked}) {
  final authBlocState = BlocCache.getBloc<AuthBloc>().state;
  if (authBlocState is! AuthAuthenticated) {
    return;
  }
  data['id'] = data['id'] ?? '${Random().nextDouble()}';
  final prevProcessed = Constants.notifsProcessed[data['id']];
  if (prevProcessed != null) {
    return;
  }

  String? reloadInventory = data['reload_inventory'];
  if (reloadInventory != null) {
    BlocCache.getBloc<InventoryBloc>().add(InventoryEventInit());
  }

  String? afrdStr = data['afrd_do'];
  if (afrdStr != null) {
    BlocCache.getBloc<RedDotInboxBloc>().add(
        RedDotInboxEventUpdate(addFriendScreenRedDot: afrdStr.parseBool()));
    Constants.notifsProcessed[data['id']] = 1;
  }

  String? ariStr = data['air_do'];
  if (ariStr != null) {
    final authState = BlocCache.getBloc<AuthBloc>().state;
    if (authState is AuthAuthenticated) {
      Constants.notifsProcessed[data['id']] = 1;
      BlocCache.getBloc<InboxActivityBloc>()
          .add(const InboxActivityInitialize());
    }
  }

  String? araStr = data['ara_do'];
  if (araStr != null) {
    final authState = BlocCache.getBloc<AuthBloc>().state;
    if (authState is AuthAuthenticated) {
      Constants.notifsProcessed[data['id']] = 1;
      BlocCache.getBloc<InboxNotificationBloc>()
          .add(const InboxNotificationInitialize());
    }
  }

  String? afsStr = data['afs_do'];
  if (afsStr != null) {
    Globals.svLastActivityFetchUtc =
        convertToLocalTime(DateTime.parse(afsStr).millisecondsSinceEpoch);
    AddFriendScreen.globalKey.currentState?.toRefreshAddFriendScreenPage();
  }

  final user = authBlocState.user;

  if (notifClicked == true &&
      (user.userFlows == UserFlow.invite
          ? (user.inviteCount ?? 0) > Constants.lateInitTotalContactsInvite
          : true)) {
    String? switchPage = data['s_p'];
    String? switchPageId = data['s_p_id'];

    if (switchPage != null) {
      try {
        toPageSwitchHandler(
            switchPage, switchPageId != null ? int.parse(switchPageId) : null);
      } catch (_) {}
    }
  }

  String? questionToolTip = data['q_tooltip'];
  if (questionToolTip != null) {
    toolTipQuestionScreenController.showTooltip();
  }
}

Future<double> getFileSizeMb(File file) async {
  final fileLength = await file.length();
  return fileLength / (1024 * 1024);
}

Future<File?> pickImage(
  ImageSource source, {
  double? maxSizeMb,
}) async {
  Future<bool> checkMaxSize(File file) async {
    if (maxSizeMb == null) return true;
    final fileSize = await getFileSizeMb(file);
    return fileSize <= maxSizeMb;
  }

  Future<File?> pickImageUsingImagePicker() async {
    final xFile = await ImagePicker().pickImage(source: source);
    return xFile == null ? null : File(xFile.path);
  }

  try {
    bool hasPermission;

    switch (source) {
      case ImageSource.camera:
        hasPermission = await handlePermission(Permission.camera);
      case ImageSource.gallery:
        hasPermission = await requestPhotosPermission();
    }

    if (!hasPermission) return null;

    File? image = await pickImageUsingImagePicker();

    if (maxSizeMb != null && image != null) {
      final isWithinMaxSize = await checkMaxSize(image);

      if (!isWithinMaxSize) {
        showErrorSnackBar('Image size should be less than $maxSizeMb MB');
        return null;
      }
    }

    return image;
  } catch (e, s) {
    handleError(
      e,
      stackTrace: s,
      id: 'pickImage',
      showSnackBar: false,
    );

    return null;
  }
}

Future<bool> allPermissionHandlerOld(context,
    {int? userId, String? pnNumber, bool? locationStrict}) async {
  if (Globals.countryDetails == null) {
    await CountryCodes.init();
    Globals.countryDetails = CountryCodes.detailsForLocale();
  }

  String? fcmToken;

  // notification
  final handledPermission = await handlePermission(Permission.notification,
      openAppSettingsIfRequired: false);

  if (handledPermission) {
    fcmToken = await initializeFcmToken();
    await AuthRepository.instance.updateFcmToken(fcmToken: fcmToken);
  }

  final authBloc = BlocCache.getBloc<AuthBloc>().state;
  if (authBloc is! AuthAuthenticated) {
    return true;
  }

  // location
  if (Globals.permissionHelperRunning == false) {
    final isOpenedPermissionPage = RouteObserverService.instance.currentRoute ==
        PermissionSettingsScreen.id;

    locationStrict =
        locationStrict == true ? locationStrict : Globals.locationStrict;

    Globals.permissionHelperRunning = true;
    try {
      final isLocationPermissionGranted =
          await LocationService.hasLocationAccess();
      if (!isLocationPermissionGranted) {
        final isGpsEnabled = await LocationService.isGpsEnabled();
        if (!isGpsEnabled) {
          await LocationService.openLocationSettings();
        } else {
          final hasLocationPermission = await LocationService.requestPermission(
              locationStrict: locationStrict);

          if (!hasLocationPermission) {
            if (locationStrict == true) {
              Globals.permissionHelperRunning = false;
              return false;
            }
          }
        }
      }

      // contact

      final isContactPermissionGranted =
          await ContactsService.isContactsPermissionGranted();

      if (!isContactPermissionGranted) {
        final hasContactPermission = await ContactsService.requestPermission();

        if (!hasContactPermission) {
          showErrorSnackBar(
            Constants.contactsRejectMessage,
          );
          Globals.permissionHelperRunning = false;
          return false;
        }
      }

      if (isOpenedPermissionPage == true) {
        Globals.navigatorKey.currentState!
            .pushNamedAndRemoveUntil(SplashScreen.id, (_) => false, arguments: {
          'callback': () {
            if (Globals.locationStrict) {
              Navigator.pushNamed(Globals.getContext()!, EditProfileScreen.id);
              Globals.editProductLocationCallBack?.call();
              Globals.editProductLocationCallBack = () {};
            }
          }
        });
      }

      LocationService.updateCurrentLocation();
      if (Constants.awaitForContacts) {
        await ContactsService.computeDifferenceAndUpdate(
            currentUserId: userId, currentUserPhoneNumber: pnNumber);
      } else {
        ContactsService.computeDifferenceAndUpdate(
            currentUserId: userId, currentUserPhoneNumber: pnNumber);
      }
    } catch (_) {}

    Globals.permissionHelperRunning = false;
  }
  return true;
}

Future<bool> allPermissionHandler(BuildContext context,
    {required Function functionToExec,
    bool locationStrict = false,
    bool runIfPermissionPage = false}) async {
  if (Globals.countryDetails == null) {
    await CountryCodes.init();
    Globals.countryDetails = CountryCodes.detailsForLocale();
  }

  String? fcmToken;

  // app tracking
  final handleAppTrackingPermission = await handlePermission(
      Permission.appTrackingTransparency,
      openAppSettingsIfRequired: false);

  Globals.appTrackingTransparency = handleAppTrackingPermission;

  // notification
  final handledPermission = await handlePermission(Permission.notification,
      openAppSettingsIfRequired: false);

  if (handledPermission) {
    fcmToken = await initializeFcmToken();
    await AuthRepository.instance.updateFcmToken(fcmToken: fcmToken);
  }

  final notifPermission = await Permission.notification.status;
  final adsTrackingPermission = await Permission.appTrackingTransparency.status;

  try {
    Globals.mixpannel?.track('notif_ads_permission_handler_event', properties: {
      'notif_permission': notifPermission.toString(),
      'ads_tracking_permission': adsTrackingPermission.toString()
    });
  } catch (_) {}

  final authBloc = BlocCache.getBloc<AuthBloc>().state;
  if (authBloc is! AuthAuthenticated) {
    return true;
  }

  bool hasGivenLocationAccess = await LocationService.hasLocationAccess();
  bool hasGivenContactAccess =
      await ContactsService.isContactsPermissionGranted();

  if (!(locationStrict ? hasGivenLocationAccess : true) ||
      !hasGivenContactAccess) {
    if (RouteObserverService.instance.currentRoute !=
        PermissionSettingsScreen.id) {
      Navigator.pushNamed(
          Globals.getContext() ?? context, PermissionSettingsScreen.id,
          arguments: {
            'locationStrict': locationStrict,
            'funcToExec': functionToExec,
          });
    }
    return false;
  }

  if (runIfPermissionPage != true) {
    await functionToExec.call();
  }

  if (hasGivenLocationAccess) {
    LocationService.updateCurrentLocation();
  }

  ContactsService.computeDifferenceAndUpdate(
      currentUserId: authBloc.user.id,
      currentUserPhoneNumber: authBloc.user.phoneNumber?.number);

  final locationPermission = await Permission.locationWhenInUse.status;
  final contactPermission = await Permission.contacts.status;
  try {
    Globals.mixpannel
        ?.track('contact_location_permission_handler_event', properties: {
      'location_permission': locationPermission.toString(),
      'contact_permission': contactPermission.toString()
    });
  } catch (_) {}

  return true;
}

String validateUserAccess(BuildContext context) {
  // final user = AuthBloc.getCurrentUser(context);
  final user = BlocCache.getBloc<AuthBloc>().getCurrentUser(context)!;

  if (!user!.hasNotSeenOnboardingScreen) {
    return SplashScreen.id;
  }
  return AddNameScreen.id;

  // final data = BlocProvider.of<SignUpBloc>(context).getUserMeta() ?? {};

  // final navigationMap = {
  //   'first_name': AddNameScreen.id,
  //   'gender': AddGenderScreen.id,
  //   'profile_pic': AddProfilePic.id,
  // };

  // final destination = navigationMap.entries
  //     .firstWhere(
  //       (entry) => !data.containsKey(entry.key),
  //       orElse: () => const MapEntry('profile_pic', AddProfilePic.id),
  //     )
  //     .value;

  // return destination;
}

String getInitials(String name) {
  List<String> splitStr = name.trim().split(" ");
  String result = '';
  for (int i = 0; i < splitStr.length; i++) {
    if (splitStr[i].isNotEmpty) {
      result = result + splitStr[i][0].toUpperCase();
    }
  }

  result = result.trim();
  return result;
}

bool checkListEquals<T>(
  List<T> list1,
  List<T> list2, {
  bool sortBeforeChecks = true,
}) {
  if (list1.length != list2.length) {
    return false;
  }

  if (sortBeforeChecks) {
    list1.sort();
    list2.sort();
  }

  for (int i = 0; i < list1.length; i++) {
    if (list1[i] != list2[i]) return false;
  }

  return true;
}

void toPageSwitchHandler(String pageName, int? id) async {
  if (!Globals.homeScreenInit) {
    Globals.notifsPageDataPending =
        NotifiPageData(pageName: pageName, pageId: id);
    return;
  }
  try {
    final globalsContext = Globals.getContext();
    if (globalsContext != null) {
      final parsedEnum = NotifNameChangeEnum.fromName(pageName);
      const mainPages = [
        'homeScreen0', // add friend screeen
        'homeScreen1', // inbox screen
        'homeScreen10', // inbox screen
        'homeScreen11', // add friend screen
        'homeScreen2', // question screen
        'homeScreen3', // profile screen
        'homeScreen4', // setting screen
      ];

      if (mainPages.contains(pageName)) {
        if (!mainPages.contains(RouteObserverService.instance.currentRoute)) {
          Globals.notifsPageDataPending =
              NotifiPageData(pageName: pageName, pageId: id);
          Navigator.pushNamedAndRemoveUntil(
              globalsContext, HomeScreen.id, (_) => false,
              arguments: {'selectedIndex': parsedEnum.intValue[0]});

          return;
        }

        CenteredTabBar.globalKey.currentState?.goToPage(parsedEnum.intValue[0]);
        if (parsedEnum.intValue.elementAtOrNull(1) != null) {
          if (InboxScreen.globalKey.currentState == null) {
            Globals.inboxInitPage = parsedEnum.intValue.elementAt(1);
          }
          InboxScreen.globalKey.currentState
              ?.changePage(parsedEnum.intValue.elementAt(1));
        }
        return;
      } else {
        if (pageName == ProfileScreen.id && id != null) {
          Navigator.pushNamed(globalsContext, ProfileScreen.id,
              arguments: {'userId': id});
          return;
        }

        if (pageName == InboxQuestionView.id && id != null) {
          final inboxData =
              await InboxRepositoryImpl.instance.getInboxData(activityId: id);

          Navigator.pushNamed(
              Globals.getContext() ?? globalsContext, InboxQuestionView.id,
              arguments: {
                'data': inboxData,
                'bgColor': Constants.lateInitColorPalette[
                    Random().nextInt(Constants.lateInitColorPalette.length)],
                'inboxDataCache': {},
              });
          return;
        }

        if (pageName == InviteScreen.id) {
          Navigator.pushNamed(
              Globals.getContext() ?? globalsContext, InviteScreen.id,
              arguments: {
                'fromScreenId': 'notif',
                'functionOnSumbit': () {},
                'finalBtnStr': 'continue'
              });

          return;
        }
      }
    }
  } catch (_) {}
}

Duration getScrollDuration(ScrollController controller) {
  const minScrollDuration = Duration(milliseconds: 250);
  const defaultScrollDuration = Duration(milliseconds: 500);
  const maxScrollDuration = Duration(seconds: 1, milliseconds: 500);

  double scrollOffsetRatio = 1;

  try {
    if (controller.positions.isNotEmpty) {
      final scrollOffset = controller.offset;
      final maxScrollOffset = controller.position.maxScrollExtent;
      scrollOffsetRatio =
          maxScrollOffset == 0 ? 0 : scrollOffset / maxScrollOffset;
    }

    final duration = defaultScrollDuration * scrollOffsetRatio;
    final scrollDuration = duration < minScrollDuration
        ? minScrollDuration
        : duration > maxScrollDuration
            ? maxScrollDuration
            : duration;

    return scrollDuration;
  } catch (_) {
    return defaultScrollDuration;
  }
}

// DateTime getServerTimestamp() {
//   final now = DateTime.now();
//   return now.add(Constants.serverTimestampAndDeviceTimeDifference);
// }
DateTime convertToLocalTime(int timestamp) {
  tz.initializeTimeZones();
  final String localTimeZoneName = DateTime.now().timeZoneName;
  final tz.Location localLocation = tz.local;
  final DateTime utcDateTime =
      DateTime.fromMillisecondsSinceEpoch(timestamp, isUtc: true);
  final tz.TZDateTime localDateTime =
      tz.TZDateTime.from(utcDateTime, localLocation);
  return localDateTime.toLocal();
}

String getTimeStamp(String timeStamp) {
  final inputDateTime = DateTime.parse(timeStamp);
  final localTime = convertToLocalTime(inputDateTime.millisecondsSinceEpoch);

  final result = timeago.format(
    localTime,
    locale: 'en_short',
    clock: DateTime.now(),
  );

  return result.replaceFirst('~', '');
}

DateTime getUtcCurrTime() {
  return DateTime.now().toUtc();
}

bool compareDates(DateTime? firstDate, DateTime? secondDate) {
  if (firstDate == null) {
    return false;
  }
  if (secondDate == null) {
    return true;
  }
  return secondDate.isBefore(firstDate);
}

DateTime getDatetime(
  int timestamp,
) {
  return convertToLocalTime(timestamp);
}

String generateRandomString(int len) {
  final r = Random.secure();
  const chars =
      'AaBbCcDdEeFfGgHhIiJjKkLlMmNnOoPpQqRrSsTtUuVvWwXxYyZz1234567890';
  return List.generate(len, (index) => chars[r.nextInt(chars.length)]).join();
}

void showNotificationbottomSheet(BuildContext context) {
  Globals.mixpannel?.track('turn on notification bottom sheet');
  return CustomBottomSheet.show(
      context: context,
      builder: (builder) {
        return SizedBox(
          child: Column(
            children: [
              CustomImageHandler(
                fontSizeFor: 31,
                imagePath: 'assets/images/permission_settings_screen_a1.png',
                shape: BoxShape.rectangle,
                width: 414.26.w,
                height: 159.6.h,
              ),
              SizedBox(
                height: 4.h,
              ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                child: Column(
                  children: [
                    Text(
                      Constants.notificationbottomSheetTitle,
                      style: context.textTheme.headingLarge
                          ?.copyWith(color: context.tokens.contentPrimaryColor),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(
                      height: 4.h,
                    ),
                    Text(
                      Constants.notificationbottomSheetSubtitle,
                      style: context.textTheme.labelMedium
                          ?.copyWith(color: Color(0xff717171)),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(
                      height: 20.h,
                    ),
                    CustomButton(
                        height: 48.h,
                        ontap: () {
                          Globals.notificationButomSheetOn = false;
                          openAppSettings();
                          HiveStorage.write('notification_pop_up',
                              getUtcCurrTime().millisecondsSinceEpoch);
                          Navigator.pop(context);
                        },
                        child: Text(
                          'turn on notifications',
                          style: context.textTheme.labelMedium
                              ?.copyWith(color: context.tokens.staticWhite),
                        )),
                    SizedBox(
                      height: 25.h,
                    ),
                  ],
                ),
              )
            ],
          ),
        );
      });
}

void ShowUpdatebottomSheet(BuildContext context) {
  Globals.mixpannel?.track('update buttom sheet opened');
  return CustomBottomSheet.show(
      context: context,
      enableDrag: Constants.showUpdatePopNotForce,
      isDismissible: Constants.showUpdatePopNotForce,
      builder: (builder) {
        return Container(
          height: 342.h,
          child: Column(
            children: [
              SizedBox(
                height: 12.h,
              ),
              CustomImageHandler(
                fontSizeFor: 31,
                imagePath: 'assets/images/duck_mobile.png',
                shape: BoxShape.rectangle,
                width: 127.83.w,
                height: 160.h,
              ),
              Padding(
                padding: EdgeInsets.symmetric(vertical: 4.h, horizontal: 20.w),
                child: Text(
                  Constants.showUpdateBannerPopupTitle,
                  style: context.textTheme.labelXLarge
                      ?.copyWith(color: context.tokens.contentPrimaryColor),
                ),
              ),
              Text(
                Constants.showUpdateBannerPopupSubTitle,
                style: context.textTheme.labelMedium
                    ?.copyWith(color: const Color(0xff717171)),
              ),
              Padding(
                padding: EdgeInsets.only(top: 28.h, left: 20.w, right: 20.w),
                child: CustomButton(
                  height: 48.h,
                  width: 320.w,
                  ontap: () {
                    launchUrl(
                      Uri.parse(Constants.lateInitRateAppLink),
                      mode: Constants.inAppWebView
                          ? LaunchMode.platformDefault
                          : LaunchMode.externalApplication,
                    );
                  },
                  child: Text(
                    Constants.showUpdateBannerPopupBtnTxt,
                    style: context.textTheme.labelLarge
                        ?.copyWith(color: context.tokens.staticWhite),
                  ),
                ),
              )
            ],
          ),
        );
      });
}
