import 'package:permission_handler/permission_handler.dart';
import 'package:yap/utils/generics.dart';

class ContactsService {
  ContactsService._();

  static const _permission = Permission.contacts;

  static Future<bool> isPermissionGranted() async {
    return await _permission.status.isGranted;
  }

  static Future<bool> requestPermission({
    bool openAppSettingsIfRequired = true,
  }) async {
    return handlePermission(_permission);
  }
}
