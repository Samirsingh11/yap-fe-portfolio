
import 'snapchat_share_platform_interface.dart';

class SnapchatShare {
  Future<String?> getPlatformVersion() {
    return SnapchatSharePlatform.instance.getPlatformVersion();
  }
}
