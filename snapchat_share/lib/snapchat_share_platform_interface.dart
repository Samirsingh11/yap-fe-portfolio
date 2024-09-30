import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import 'snapchat_share_method_channel.dart';

abstract class SnapchatSharePlatform extends PlatformInterface {
  /// Constructs a SnapchatSharePlatform.
  SnapchatSharePlatform() : super(token: _token);

  static final Object _token = Object();

  static SnapchatSharePlatform _instance = MethodChannelSnapchatShare();

  /// The default instance of [SnapchatSharePlatform] to use.
  ///
  /// Defaults to [MethodChannelSnapchatShare].
  static SnapchatSharePlatform get instance => _instance;

  /// Platform-specific implementations should set this with their own
  /// platform-specific class that extends [SnapchatSharePlatform] when
  /// they register themselves.
  static set instance(SnapchatSharePlatform instance) {
    PlatformInterface.verifyToken(instance, _token);
    _instance = instance;
  }

  Future<String?> getPlatformVersion() {
    throw UnimplementedError('platformVersion() has not been implemented.');
  }
}
