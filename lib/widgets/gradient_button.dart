import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:yap/theme/theme_extensions.dart';

enum GradientButtonType {
  gradient,
  compactAndRounded,
  icon,
}

class GradientButton extends StatelessWidget {
  const GradientButton(
      {super.key,
      required String this.text,
      this.size,
      this.defRadius,
      this.gradientColors,
      this.edgeInsets,
      this.prefixIcon,
      required this.onTap,
      this.applyGradient = true,
      this.textColor})
      : type = GradientButtonType.gradient;

  const GradientButton.compactAndRounded(
      {super.key,
      this.edgeInsets,
      this.gradientColors,
      this.defRadius,
      this.size,
      required String this.text,
      this.prefixIcon,
      required this.onTap,
      this.applyGradient = true,
      this.textColor})
      : type = GradientButtonType.compactAndRounded;

  const GradientButton.icon(
      {super.key,
      this.size,
      this.gradientColors,
      this.defRadius,
      this.edgeInsets,
      required Widget icon,
      required this.onTap,
      this.applyGradient = true,
      this.textColor})
      : prefixIcon = icon,
        text = null,
        type = GradientButtonType.icon;

  final String? text;
  final int? defRadius;
  final Widget? prefixIcon;
  final List<Color>? gradientColors;
  final bool applyGradient;
  final GradientButtonType type;
  final VoidCallback? onTap;
  final Color? textColor;
  final Size? size;
  final EdgeInsets? edgeInsets;

  @override
  Widget build(BuildContext context) {
    final double radius = defRadius?.r ??
        switch (type) {
          GradientButtonType.gradient => 4.r,
          GradientButtonType.compactAndRounded => 120.r,
          GradientButtonType.icon => 69.r,
        };

    final double iconGap = switch (type) {
      GradientButtonType.gradient => 8,
      GradientButtonType.compactAndRounded => 4,
      GradientButtonType.icon => 0,
    };

    final EdgeInsets padding = switch (type) {
      GradientButtonType.gradient => edgeInsets ??
          EdgeInsets.symmetric(
            horizontal: 16.w,
          ).copyWith(top: 16.5.h, bottom: 18.5.h),
      GradientButtonType.compactAndRounded => applyGradient
          ? edgeInsets ??
              EdgeInsets.symmetric(
                horizontal: 12.w,
              ).copyWith(top: 8.h, bottom: 10.h)
          : edgeInsets ??
              EdgeInsets.symmetric(vertical: 10.h, horizontal: 24.w),
      GradientButtonType.icon => EdgeInsets.zero,
    };

    final TextStyle? style = switch (type) {
      GradientButtonType.gradient => context.textTheme.labelLarge?.copyWith(
          color: applyGradient
              ? context.tokens.staticWhite
              : textColor ?? context.tokens.contentTertiaryColor,
        ),
      GradientButtonType.compactAndRounded =>
        context.textTheme.labelMedium?.copyWith(
          color: applyGradient
              ? context.tokens.staticWhite
              : textColor ?? context.tokens.contentTertiaryColor,
        ),
      GradientButtonType.icon => null,
    };

    return Container(
      width: size?.width.w,
      height: size?.height.h,
      clipBehavior: Clip.hardEdge,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          width: 1.w,
          color: applyGradient
              ? const Color(0xFF2A5FDF)
              : context.tokens.surfaceSecondaryColor,
          strokeAlign: BorderSide.strokeAlignInside,
        ),
        gradient: applyGradient
            ? LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: gradientColors ??
                    [
                      Color(0xFF427DFF),
                      Color(0xFF2F1EF3),
                    ],
              )
            : null,
        color: applyGradient ? null : context.tokens.surfaceSecondaryColor,
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(radius),
        child: Padding(
          padding: padding,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (prefixIcon != null) ...{
                prefixIcon!,
                SizedBox(width: iconGap.w),
              },
              if (text != null)
                Text(
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  text!,
                  style: style,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
