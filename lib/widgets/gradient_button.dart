import 'package:flutter/material.dart';
import 'package:yap/theme/theme_extensions.dart';

enum GradientButtonType {
  gradient,
  compactAndRounded,
  icon,
}

class GradientButton extends StatelessWidget {
  const GradientButton({
    super.key,
    required String this.text,
    this.prefixIcon,
    required this.onTap,
    this.applyGradient = true,
    this.disabledTextColor,
    this.padding,
  }) : type = GradientButtonType.gradient;

  const GradientButton.compactAndRounded({
    super.key,
    required String this.text,
    this.prefixIcon,
    required this.onTap,
    this.applyGradient = true,
    this.disabledTextColor,
    this.padding,
  }) : type = GradientButtonType.compactAndRounded;

  const GradientButton.icon({
    super.key,
    required Widget icon,
    required this.onTap,
    this.applyGradient = true,
    this.disabledTextColor,
    this.padding,
  })  : prefixIcon = icon,
        text = null,
        type = GradientButtonType.icon;

  final String? text;
  final Widget? prefixIcon;
  final bool applyGradient;
  final GradientButtonType type;
  final VoidCallback? onTap;
  final Color? disabledTextColor;
  final EdgeInsets? padding;

  @override
  Widget build(BuildContext context) {
    final double radius = switch (type) {
      GradientButtonType.gradient => 8,
      GradientButtonType.compactAndRounded => 120,
      GradientButtonType.icon => 69,
    };

    final double iconGap = switch (type) {
      GradientButtonType.gradient => 8,
      GradientButtonType.compactAndRounded => 4,
      GradientButtonType.icon => 0,
    };

    final EdgeInsets buttonPadding = padding ??
        switch (type) {
          GradientButtonType.gradient => const EdgeInsets.symmetric(
              horizontal: 16,
            ).copyWith(top: 16.5, bottom: 18.5),
          GradientButtonType.compactAndRounded => applyGradient
              ? const EdgeInsets.symmetric(
                  horizontal: 12,
                ).copyWith(top: 8, bottom: 10)
              : const EdgeInsets.symmetric(vertical: 10, horizontal: 24),
          GradientButtonType.icon => EdgeInsets.zero,
        };

    final TextStyle? style = switch (type) {
      GradientButtonType.gradient => context.textTheme.labelLarge?.copyWith(
          color: applyGradient
              ? context.tokens.staticWhite
              : disabledTextColor ?? context.tokens.contentTertiaryColor,
        ),
      GradientButtonType.compactAndRounded =>
        context.textTheme.labelMedium?.copyWith(
          color: applyGradient
              ? context.tokens.staticWhite
              : disabledTextColor ?? context.tokens.contentTertiaryColor,
        ),
      GradientButtonType.icon => null,
    };

    final bool disabled = onTap == null;
    final double opacity = onTap == null ? 0.5 : 1;

    return Container(
      clipBehavior: Clip.hardEdge,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          width: 1,
          color: applyGradient
              ? const Color(0xFF2A5FDF).withOpacity(opacity)
              : context.tokens.surfaceSecondaryColor,
          strokeAlign: BorderSide.strokeAlignInside,
        ),
        gradient: applyGradient
            ? LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  const Color(0xFF427DFF).withOpacity(opacity),
                  const Color(0xFF2F1EF3).withOpacity(opacity),
                ],
              )
            : null,
        color: applyGradient ? null : context.tokens.surfaceSecondaryColor,
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(radius),
        child: Padding(
          padding: buttonPadding,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (prefixIcon != null) ...{
                prefixIcon!,
                SizedBox(width: iconGap),
              },
              if (text != null) Text(text!, style: style),
            ],
          ),
        ),
      ),
    );
  }
}
