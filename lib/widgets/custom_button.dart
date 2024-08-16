import 'dart:math';

import 'package:control_style/control_style.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:smooth_corner/smooth_corner.dart';
import 'package:social_share/social_share.dart';
import 'package:yap/utils/generics.dart';
import 'package:yap/widgets/custom_inner_shadow.dart';

class CustomButton extends StatelessWidget {
  final double? width;
  final double? height;
  final bool? useGradient;
  final VoidCallback ontap;
  final LinearGradient? gradient;
  final List<Color>? gradientColors;
  final Color? solidColor;
  final Color? borderColor;
  final bool? expanded;
  final bool? flexible;
  final EdgeInsets? padding;
  final double? borderRadius;
  final Widget child;
  final bool useShadow;

  const CustomButton({
    Key? key,
    this.width,
    this.height,
    this.gradientColors,
    required this.ontap,
    this.useGradient = true,
    this.borderColor,
    this.flexible,
    this.useShadow = true,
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
    final finalWidth = width ?? 320.w;
    final finalHeight = height ?? 48.h;

    final button = Container(
      width: width,
      height: height,
      decoration: ShapeDecoration(
        gradient: useGradient == true
            ? gradient ??
                LinearGradient(
                  begin: const Alignment(0.00, -1.00),
                  end: const Alignment(0, 1),
                  colors:
                      gradientColors ?? [Color(0xFF427DFF), Color(0xFF2F1EF3)],
                )
            : null,
        color: useGradient == true ? null : solidColor,
        shape: SmoothRectangleBorder(
          smoothness: 1,
          side: BorderSide(
            width: 1,
            color: borderColor ??
                (gradientColors?.isNotEmpty == true
                    ? gradientColors![0]
                    : null) ??
                solidColor ??
                const Color(0xFF2F1EF3),
          ),
          borderRadius: BorderRadius.circular(borderRadius ?? 8),
        ),
      ),
      foregroundDecoration: useGradient == true && useShadow
          ? BoxDecoration(
              borderRadius: BorderRadius.circular(borderRadius ?? 8),
              gradient: LinearGradient(
                begin: const Alignment(0, -1),
                end: const Alignment(0, 1),
                colors: [
                  Color(0xffFFFFFF).withOpacity(0.17),
                  Colors.transparent,
                ],
              ),
            )
          : null,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius ?? 8),
        child: Stack(
          children: [
            if (useGradient == true && useShadow)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Container(
                  height: finalHeight * 0.5,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: const Alignment(0, 1),
                      end: const Alignment(0, 0.5),
                      colors: [
                        Color(0xff000000).withOpacity(0.30),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
            Center(
              child: padding != null
                  ? Padding(
                      padding: padding!,
                      child: child,
                    )
                  : child,
            ),
          ],
        ),
      ),
    );

    return GestureDetector(
        onTap: ontap,
        child: expanded == true ? Expanded(child: button) : button);
  }
}

class CustomButtonDanger extends StatelessWidget {
  final double? width;
  final double? height;
  final bool? useGradient;
  final VoidCallback ontap;
  final LinearGradient? gradient;
  final Color? solidColor;
  final Color? borderColor;
  final bool? expanded;
  final EdgeInsets? padding;
  final double? borderRadius;
  final Widget child;
  final bool useShadow;

  const CustomButtonDanger({
    Key? key,
    this.width,
    this.height,
    required this.ontap,
    this.useGradient = true,
    this.borderColor,
    this.useShadow = true,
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
    final finalWidth = width ?? 320.w;
    final finalHeight = height ?? 48.h;

    final button = Container(
      width: width,
      height: height,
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
          side: BorderSide(
            width: 1,
            color: borderColor ?? const Color(0xFF2F1EF3),
          ),
          borderRadius: BorderRadius.circular(borderRadius ?? 8),
        ),
      ),
      foregroundDecoration: useGradient == true && useShadow
          ? BoxDecoration(
              borderRadius: BorderRadius.circular(borderRadius ?? 8),
              gradient: LinearGradient(
                begin: const Alignment(0, -1),
                end: const Alignment(0, 1),
                colors: [
                  Color(0xffFFFFFF).withOpacity(0.17),
                  Colors.transparent,
                ],
              ),
            )
          : null,
      child: Stack(
        children: [
          if (useGradient == true && useShadow)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                height: finalHeight * 0.5,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(borderRadius ?? 8),
                    bottomRight: Radius.circular(borderRadius ?? 8),
                  ),
                  gradient: LinearGradient(
                    begin: const Alignment(0, 1),
                    end: const Alignment(0, 0.5),
                    colors: [
                      Color(0xff000000).withOpacity(0.30),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          Center(
              child: padding != null
                  ? Padding(
                      padding: padding!,
                      child: child,
                    )
                  : child),
        ],
      ),
    );

    return InkWell(
        onTap: ontap,
        child: expanded == true ? Expanded(child: button) : button);
  }
}
