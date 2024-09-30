import 'package:flutter_test/flutter_test.dart';
import 'package:snapchat_share/snapchat_share.dart';
import 'package:snapchat_share/snapchat_share_platform_interface.dart';
import 'package:snapchat_share/snapchat_share_method_channel.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

class MockSnapchatSharePlatform
    with MockPlatformInterfaceMixin
    implements SnapchatSharePlatform {
  @override
  Future<String?> getPlatformVersion() => Future.value('42');
}

void main() {
  final SnapchatSharePlatform initialPlatform = SnapchatSharePlatform.instance;

  test('$MethodChannelSnapchatShare is the default instance', () {
    expect(initialPlatform, isInstanceOf<MethodChannelSnapchatShare>());
  });

  test('getPlatformVersion', () async {
    SnapchatShare snapchatSharePlugin = SnapchatShare();
    MockSnapchatSharePlatform fakePlatform = MockSnapchatSharePlatform();
    SnapchatSharePlatform.instance = fakePlatform;

    expect(await snapchatSharePlugin.getPlatformVersion(), '42');
  });
}
