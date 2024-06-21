import 'dart:convert';
import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:yap/utils/custom_bloc_observer.dart';
import 'package:yap/widgets/custom_snack_bar.dart';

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
