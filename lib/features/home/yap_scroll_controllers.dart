import 'package:flutter/material.dart';
import 'package:yap/utils/generics.dart';

extension ScrollControllerX on ScrollController {
  void triggerPullDown() {
    if (positions.isNotEmpty) {
      animateTo(
        -100,
        duration: getScrollDuration(this),
        curve: Curves.ease,
      );
    }
  }
}

enum YapScrollControllers {
  inboxActivities,
  inboxNotifications;

  static final _controllers = <YapScrollControllers, ScrollController>{};

  ScrollController get controller =>
      _controllers[this] ??= ScrollController(debugLabel: name);

  static updateController({
    required YapScrollControllers id,
    required ScrollController controller,
  }) {
    final oldController = _controllers[id];
    oldController?.dispose();
    _controllers[id] = controller;
  }

  void triggerPullDown() => controller.triggerPullDown();

  static void registerControllers() {
    for (final id in YapScrollControllers.values) {
      _controllers[id] ??= ScrollController(debugLabel: id.name);
    }
  }

  static void disposeControllers() {
    _controllers.forEach((_, controller) => controller.dispose());
    _controllers.clear();
  }
}
