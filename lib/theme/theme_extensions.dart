import 'package:flutter/material.dart' hide ButtonStyle;
import 'package:yap/theme/app_theme.dart';

extension MyBuildContextExtension on BuildContext {
  ThemeData get theme => Theme.of(this);

  TextTheme get textTheme => theme.textTheme;

  FigmaTokens get tokens => theme.tokens;

  SnackBarStyle get snackBarStyle => theme.snackBarStyle;
}

extension TextThemeExtension on TextTheme {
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
}

extension MyThemeExtension on ThemeData {
  FigmaTokens get tokens => extension<FigmaTokens>()!;

  SnackBarStyle get snackBarStyle => extension<SnackBarStyle>()!;
}
