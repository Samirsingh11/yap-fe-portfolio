import 'package:flutter/material.dart' hide ButtonStyle;
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:yap/theme/app_theme.dart';

extension MyBuildContextExtension on BuildContext {
  ThemeData get theme => Theme.of(this);

  TextTheme get textTheme => theme.textTheme;

  FigmaTokens get tokens => theme.tokens;

  SnackBarStyle get snackBarStyle => theme.snackBarStyle;
}

extension TextThemeExtension on TextTheme {
  TextStyle? get paragraphMedium => TextStyle(
        fontFamily: AppTheme.fontFamily,
        fontSize: 14.sp,
        fontWeight: FontWeight.w500,
        height: 1.28.h,
      );

  TextStyle? get paragraphLarge => TextStyle(
        fontFamily: AppTheme.fontFamily,
        fontSize: 16.sp,
        fontWeight: FontWeight.w500,
        height: 1.28.h,
      );

  TextStyle? get paragraphSmall => TextStyle(
        fontFamily: AppTheme.fontFamily,
        fontSize: 12.sp,
        fontWeight: FontWeight.w500,
        height: 1.28.h,
      );

  TextStyle? get headingMedium => TextStyle(
        fontFamily: AppTheme.fontFamily,
        height: 1.2.h,
        fontSize: 20.sp,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.4,
      );

  TextStyle? get labelXLarge => TextStyle(
        fontFamily: AppTheme.fontFamily,
        fontSize: 18.sp,
        fontWeight: FontWeight.w600,
        height: 1.33.h,
        letterSpacing: -0.18,
      );

  TextStyle? get kalam => TextStyle(
        fontFamily: 'Kalam',
        fontSize: 90.72.sp,
        fontWeight: FontWeight.w400,
        height: 1.h,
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
