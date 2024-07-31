import 'package:flutter/material.dart';

class GradientText extends StatelessWidget {
  GradientText(this.text,
      {super.key, required this.gradient, this.style, this.alignCenter});

  final String text;
  final TextStyle? style;
  final Gradient gradient;
  bool? alignCenter;

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      blendMode: BlendMode.srcIn,
      shaderCallback: (bounds) => gradient.createShader(
        Rect.fromLTWH(0, 0, bounds.width, bounds.height),
      ),
      child: Text(
        text,
        style: style,
        textAlign: alignCenter == true ? TextAlign.center : TextAlign.start,
      ),
    );
  }
}
