import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:screenshot/screenshot.dart';
import 'package:yap/utils/constants.dart';

class ScreenshotWidget extends StatefulWidget {
  final Widget child;
  final Function(
    Uint8List,
  ) onScreenshotTaken;

  final double quality;
  final Size size;
  final int imageLoadTimeMin;

  ScreenshotWidget(
      {required this.child,
      required this.onScreenshotTaken,
      required this.size,
      required this.quality,
      this.imageLoadTimeMin = 250});

  @override
  _ScreenshotWidgetState createState() => _ScreenshotWidgetState();
}

class _ScreenshotWidgetState extends State<ScreenshotWidget> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => takeScreenshot());
  }

  void takeScreenshot() {
    try {
      ScreenshotController()
          .captureFromWidget(widget.child,
              pixelRatio: widget.quality,
              delay: Duration(milliseconds: Constants.imgLoadTimeMilis + 1000),
              targetSize: widget.size)
          .then(widget.onScreenshotTaken);
    } catch (e) {
      Future.delayed(Duration(seconds: Constants.fallbackScreenshotWidgetWait));

      ScreenshotController()
          .captureFromWidget(widget.child,
              pixelRatio: widget.quality,
              delay: Duration(milliseconds: Constants.imgLoadTimeMilis + 1000),
              targetSize: widget.size)
          .then(widget.onScreenshotTaken);
    }
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(child: widget.child);
  }
}
