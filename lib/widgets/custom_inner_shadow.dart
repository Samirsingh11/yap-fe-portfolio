import 'package:flutter/material.dart';
import 'package:smooth_corner/smooth_corner.dart';

class InnerShadowParams {
  final Alignment startAlignment;
  final Alignment endAlignment;
  final List<Color> colors;

  InnerShadowParams({
    required this.startAlignment,
    required this.endAlignment,
    required this.colors,
  });
}

class InnerShadow extends StatelessWidget {
  const InnerShadow(
      {Key? key,
      required this.child,
      this.topShadow,
      this.bottomShadow,
      this.leftShadow,
      this.rightShadow,
      this.borderRadius = 8.0,
      required this.shape})
      : super(key: key);

  final Widget child;
  final InnerShadowParams? topShadow;
  final InnerShadowParams? bottomShadow;
  final InnerShadowParams? leftShadow;
  final InnerShadowParams? rightShadow;
  final SmoothRectangleBorder shape;

  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: Stack(
        children: [
          child,
          if (topShadow != null) _buildShadow(topShadow!),
          if (bottomShadow != null) _buildShadow(bottomShadow!),
          if (leftShadow != null) _buildShadow(leftShadow!),
          if (rightShadow != null) _buildShadow(rightShadow!),
        ],
      ),
    );
  }

  Widget _buildShadow(InnerShadowParams params) {
    return Positioned.fill(
      child: IgnorePointer(
        child: Container(
          decoration: ShapeDecoration(
            shape: shape,
            gradient: LinearGradient(
              begin: params.startAlignment,
              end: params.endAlignment,
              colors: params.colors,
            ),
          ),
        ),
      ),
    );
  }
}
