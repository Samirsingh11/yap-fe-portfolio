import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:social_share/social_share.dart';

class CustomButton extends StatelessWidget {
  final double? width;
  final double? height;
  final bool? useGradient;
  final VoidCallback ontap;
  final LinearGradient? gradient;
  final Color? solidColor;
  final Color? borderColor;
  final bool? expanded;
  final EdgeInsetsGeometry? padding;
  final double? borderRadius;
  final Widget child;

  const CustomButton({
    Key? key,
    this.width,
    this.height,
    required this.ontap,
    this.useGradient = true,
    this.borderColor,
    this.gradient,
    this.solidColor = const Color(0xFF427DFF),
    this.expanded = false,
    this.padding =
        const EdgeInsets.only(top: 6, left: 43, right: 43, bottom: 8),
    this.borderRadius = 8.0,
    required this.child,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final button = Container(
      width: width ?? 320.w,
      height: height ?? 48.h,
      padding: padding,
      decoration: ShapeDecoration(
        gradient: useGradient == true
            ? gradient ??
                const LinearGradient(
                  begin: Alignment(0.00, -1.00),
                  end: Alignment(0, 1),
                  colors: [Color(0xFF427DFF), Color(0xFF2F1EF3)],
                )
            : null,
        color: useGradient == true ? null : solidColor,
        shape: RoundedRectangleBorder(
          side: BorderSide(width: 1, color: borderColor ?? Color(0xFF2F1EF3)),
          borderRadius: BorderRadius.circular(borderRadius ?? 8),
        ),
      ),
      child: Center(child: child),
    );

    return InkWell(
        onTap: ontap,
        child: expanded == true ? Expanded(child: button) : button);
  }
}
