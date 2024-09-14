import 'dart:ui';

import 'package:flutter/material.dart' hide ButtonStyle;
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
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

  TextStyle? get headingSmall => TextStyle(
        fontFamily: AppTheme.fontFamily,
        height: 0.83.h,
        fontSize: 18.sp,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.4,
      );

  TextStyle? get headingXSmall => TextStyle(
        fontFamily: AppTheme.fontFamily,
        height: 0.80.h,
        fontSize: 16.sp,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.4,
      );

  TextStyle? get headingLarge => TextStyle(
        fontFamily: AppTheme.fontFamily,
        height: 0.84444.h,
        fontSize: 24.sp,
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

  TextStyle? get labelXSmall => TextStyle(
        fontFamily: AppTheme.fontFamily,
        fontSize: 10.sp,
        fontWeight: FontWeight.w600,
        height: (10 / 14).h,
      );

  TextStyle? get kalamBig => const TextStyle(
      fontFamily: 'Kalam',
      fontSize: 90.72,
      fontWeight: FontWeight.w700,
      height: 1);

  TextStyle? get kalamNormal => const TextStyle(
      fontFamily: 'Kalam',
      fontSize: 17.78,
      fontWeight: FontWeight.w700,
      height: 1);

  TextStyle? get kalam64 => const TextStyle(
      fontFamily: 'Kalam',
      fontSize: 32,
      fontWeight: FontWeight.w700,
      height: 1);

  TextStyle? get kalam104 => const TextStyle(
      fontFamily: 'Kalam',
      fontSize: 52,
      fontWeight: FontWeight.w700,
      height: 1);

  // TextStyle? get kalam64 => GoogleFonts.kalam(
  //       fontSize: 32.sp,
  //       fontWeight: FontWeight.w700,
  //       height: 1.h,
  //     );

  TextStyle? get kalam76 => const TextStyle(
      fontFamily: 'Kalam',
      fontSize: 38,
      fontWeight: FontWeight.w700,
      height: 1);

  TextStyle? get kalam48 => const TextStyle(
      fontFamily: 'Kalam',
      fontSize: 24,
      fontWeight: FontWeight.w700,
      height: 1);

  TextStyle? get kalam40 => const TextStyle(
      fontFamily: 'Kalam',
      fontSize: 18,
      fontWeight: FontWeight.w700,
      height: 1);

  TextStyle? get kalam36 => const TextStyle(
      fontFamily: 'Kalam',
      fontSize: 16,
      fontWeight: FontWeight.w700,
      height: 1);
}

extension MyThemeExtension on ThemeData {
  FigmaTokens get tokens => extension<FigmaTokens>()!;

  SnackBarStyle get snackBarStyle => extension<SnackBarStyle>()!;
}

extension ColorX on Color {
  ColorFilter? get srcInColorFilter => ColorFilter.mode(this, BlendMode.srcIn);
}
