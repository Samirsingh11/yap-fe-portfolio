import 'dart:io';

import 'package:permission_handler/permission_handler.dart';
import 'package:yap/utils/custom_bloc_observer.dart';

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

Future<bool> handlePermission(
  Permission permission, {
  bool openAppSettingsIfRequired = true,
}) async {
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
