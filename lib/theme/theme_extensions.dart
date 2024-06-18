import 'package:flutter/material.dart' hide ButtonStyle;
import 'package:yap/theme/app_theme.dart';

extension MyBuildContextExtension on BuildContext {
  ThemeData get theme => Theme.of(this);

  TextTheme get textTheme => theme.textTheme;

  FigmaTokens get tokens => theme.tokens;
}

extension MyThemeExtension on ThemeData {
  FigmaTokens get tokens => extension<FigmaTokens>()!;
}
