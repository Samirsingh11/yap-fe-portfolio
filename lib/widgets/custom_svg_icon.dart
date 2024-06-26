import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:yap/theme/theme_extensions.dart';

class CustomSvgIcon extends StatelessWidget {
  final String iconPath;
  final Color? color;
  final double? width;
  final double? height;
  final BoxFit fit;

  const CustomSvgIcon(
    this.iconPath, {
    super.key,
    this.color,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
  });

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      iconPath,
      width: width,
      height: height,
      colorFilter: color?.srcInColorFilter,
      fit: fit,
    );
  }
}
