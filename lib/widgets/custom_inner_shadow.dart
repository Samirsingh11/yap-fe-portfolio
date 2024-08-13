import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

// not working used foregroundDecoration and then stacked multiple containers
class InnerShadow extends SingleChildRenderObjectWidget {
  const InnerShadow({
    Key? key,
    this.shadows = const <Shadow>[],
    Widget? child,
  }) : super(key: key, child: child);

  final List<Shadow> shadows;

  @override
  RenderObject createRenderObject(BuildContext context) {
    final renderObject = _RenderInnerShadow();
    updateRenderObject(context, renderObject);
    return renderObject;
  }

  @override
  void updateRenderObject(
      BuildContext context, _RenderInnerShadow renderObject) {
    renderObject.shadows = shadows;
  }
}

class _RenderInnerShadow extends RenderProxyBox {
  late List<Shadow> shadows;

  @override
  void paint(PaintingContext context, Offset offset) {
    if (child == null) return;
    final bounds = offset & size;

    // Save the canvas state for the main child
    context.canvas.saveLayer(bounds, Paint());
    context.paintChild(child!, offset);

    // Draw shadows on a separate layer
    for (final shadow in shadows) {
      final shadowRect = bounds.inflate(shadow.blurSigma);
      final shadowPaint = Paint()
        ..blendMode = BlendMode.dstOut
        ..colorFilter = ColorFilter.mode(shadow.color, BlendMode.srcIn)
        ..imageFilter = ImageFilter.blur(
            sigmaX: shadow.blurSigma, sigmaY: shadow.blurSigma);

      // Save the canvas state for each shadow
      context.canvas.saveLayer(shadowRect, shadowPaint);
      context.canvas.translate(-shadow.offset.dx, -shadow.offset.dy);
      context.paintChild(child!, offset);
      context.canvas.restore(); // Restore canvas state after painting shadow
    }

    context.canvas.restore(); // Restore canvas state after painting main child
  }
}
