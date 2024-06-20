import 'package:flutter/material.dart';
import 'package:yap/theme/theme_extensions.dart';

class GradientButton extends StatelessWidget {
  const GradientButton({
    super.key,
    required this.text,
    this.prefixIcon,
    required this.onTap,
    this.applyGradient = true,
  });

  final String text;
  final Widget? prefixIcon;
  final bool applyGradient;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.hardEdge,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          width: 1,
          color: applyGradient
              ? const Color(0xFF2A5FDF)
              : context.tokens.surfaceSecondaryColor,
          strokeAlign: BorderSide.strokeAlignInside,
        ),
        gradient: applyGradient
            ? const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFF427DFF),
                  Color(0xFF2F1EF3),
                ],
              )
            : null,
        color: applyGradient ? null : context.tokens.surfaceSecondaryColor,
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 16,
          ).copyWith(top: 16.5, bottom: 18.5),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (prefixIcon != null) ...{
                prefixIcon!,
                const SizedBox(width: 8),
              },
              Text(
                text,
                style: context.textTheme.labelLarge?.copyWith(
                  color: applyGradient
                      ? context.tokens.staticWhite
                      : context.tokens.contentPrimaryColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
