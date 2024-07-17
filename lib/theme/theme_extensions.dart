import 'package:flutter/material.dart' hide ButtonStyle;
import 'package:yap/theme/app_theme.dart';

extension MyBuildContextExtension on BuildContext {
  ThemeData get theme => Theme.of(this);

  TextTheme get textTheme => theme.textTheme;

  FigmaTokens get tokens => theme.tokens;

  SnackBarStyle get snackBarStyle => theme.snackBarStyle;
}

extension TextThemeExtension on TextTheme {
  TextStyle? get paragraphSmall => const TextStyle(
        fontFamily: AppTheme.fontFamily,
        fontSize: 12,
        fontWeight: FontWeight.w500,
        height: 1.33,
      );

  TextStyle? get paragraphMedium => const TextStyle(
        fontFamily: AppTheme.fontFamily,
        fontSize: 14,
        fontWeight: FontWeight.w500,
        height: 1.28,
      );

  TextStyle? get labelXLarge => const TextStyle(
        fontFamily: AppTheme.fontFamily,
        fontSize: 18,
        fontWeight: FontWeight.w600,
        height: 1.33,
        letterSpacing: -0.18,
      );

  TextStyle? get kalam => const TextStyle(
        fontFamily: 'Kalam',
        fontSize: 90.72,
        fontWeight: FontWeight.w400,
        height: 1,
        letterSpacing: -5.44,
      );
}

extension MyThemeExtension on ThemeData {
  FigmaTokens get tokens => extension<FigmaTokens>()!;

  SnackBarStyle get snackBarStyle => extension<SnackBarStyle>()!;
}

extension ColorX on Color {
  ColorFilter? get srcInColorFilter => ColorFilter.mode(this, BlendMode.srcIn);
}
