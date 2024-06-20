import 'dart:io';

import 'package:permission_handler/permission_handler.dart';
import 'package:yap/utils/custom_bloc_observer.dart';
import 'package:yap/utils/globals.dart';

class ContactsService {
  ContactsService._();

  static const _permission = Permission.contacts;

  static Future<bool> isPermissionGranted() async {
    return await _permission.status.isGranted;
  }

  static Future<bool> requestPermission({
    bool openAppSettingsIfRequired = true,
  }) async {
    try {
      if (Platform.isIOS) {
        final currStatus = await _permission.status;
        if (currStatus.isPermanentlyDenied) {
          if (openAppSettingsIfRequired) {
            // TODO: update
            // Globals.skipNextFGBGHandlerExecution = true;
            openAppSettings();
          }
          return false;
        } else {
          final status = await _permission.request();
          if (status.isLimited) return true;
          if (!status.isGranted) return false;
        }
      } else if (Platform.isAndroid) {
        final shouldShow = await _permission.shouldShowRequestRationale;
        final status = await _permission.request();

        if (status.isPermanentlyDenied && !shouldShow) {
          if (openAppSettingsIfRequired) {
            // TODO: update
            // Globals.skipNextFGBGHandlerExecution = true;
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
}
