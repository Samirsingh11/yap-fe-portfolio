import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

enum MessageResult { success, dismissed, failed, unknown }

class NativeIMessageService {
  static const platform = MethodChannel('app.theyap.messagechannel');

  static Future<ShareResultStatus> sendMessage(
      String recipient, String body) async {
    try {
      final String result = await platform.invokeMethod('sendMessage', {
        'recipient': recipient,
        'body': body,
      });
      return _parseResult(result);
    } on PlatformException catch (e) {
      return ShareResultStatus.unavailable;
    }
  }

  static ShareResultStatus _parseResult(String result) {
    switch (result) {
      case 'success':
        return ShareResultStatus.success;
      case 'dismissed':
        return ShareResultStatus.dismissed;
      case 'failed':
        return ShareResultStatus.dismissed;
      default:
        return ShareResultStatus.unavailable;
    }
  }
}
