import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'snapchat_share_platform_interface.dart';

/// An implementation of [SnapchatSharePlatform] that uses method channels.
class MethodChannelSnapchatShare extends SnapchatSharePlatform {
  /// The method channel used to interact with the native platform.
  @visibleForTesting
  final methodChannel = const MethodChannel('snapchat_share');

  @override
  Future<String?> getPlatformVersion() async {
    final version = await methodChannel.invokeMethod<String>('getPlatformVersion');
    return version;
  }
}
