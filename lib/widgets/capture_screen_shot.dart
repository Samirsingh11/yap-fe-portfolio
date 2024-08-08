import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/cupertino.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'dart:ui' as ui;
import 'package:flutter/widgets.dart';
import 'package:path_provider/path_provider.dart';

Future<String?> captureWidgetToFile(Widget widget,
    {double pixelRatio = 3.0}) async {
  try {
    final RenderRepaintBoundary repaintBoundary = RenderRepaintBoundary();

    final FlutterView view =
        WidgetsBinding.instance.platformDispatcher.views.first;
    final RenderView renderView = RenderView(
      view: view,
      child: RenderPositionedBox(child: repaintBoundary),
      configuration: ViewConfiguration(
        physicalConstraints: BoxConstraints(
          maxWidth: view.physicalSize.width,
          maxHeight: view.physicalSize.height,
        ),
        logicalConstraints: BoxConstraints(
          maxWidth: view.physicalSize.width / view.devicePixelRatio,
          maxHeight: view.physicalSize.height / view.devicePixelRatio,
        ),
        devicePixelRatio: view.devicePixelRatio,
      ),
    );

    final PipelineOwner pipelineOwner = PipelineOwner();
    final BuildOwner buildOwner = BuildOwner(focusManager: FocusManager());

    pipelineOwner.rootNode = renderView;
    renderView.prepareInitialFrame();

    final RenderObjectToWidgetElement<RenderBox> rootElement =
        RenderObjectToWidgetAdapter<RenderBox>(
      container: repaintBoundary,
      child: widget,
    ).attachToRenderTree(buildOwner);

    buildOwner.buildScope(rootElement);
    buildOwner.finalizeTree();

    pipelineOwner.flushLayout();
    pipelineOwner.flushCompositingBits();
    pipelineOwner.flushPaint();

    final ui.Image image =
        await repaintBoundary.toImage(pixelRatio: pixelRatio);
    final ByteData? byteData =
        await image.toByteData(format: ui.ImageByteFormat.png);

    if (byteData != null) {
      final Directory tempDir = await getTemporaryDirectory();
      final String filePath =
          '${tempDir.path}/widget_capture_${DateTime.now().millisecondsSinceEpoch}.png';
      final File file = File(filePath);
      await file.writeAsBytes(byteData.buffer.asUint8List());
      return filePath;
    }
  } catch (e) {
    rethrow;
  }
  return null;
}
