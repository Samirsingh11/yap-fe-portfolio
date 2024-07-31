import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

part 'figma_tokens.dart';
part 'snack_bar_style.dart';

class AppTheme {
  static const fontFamily = 'VisbyRoundCF';

  static final lightTheme = ThemeData(
    fontFamily: fontFamily,
    scaffoldBackgroundColor: Colors.white,
    textSelectionTheme: const TextSelectionThemeData(
      cursorColor: Colors.black,
    ),
    appBarTheme: AppBarTheme(
      scrolledUnderElevation: 0,
      toolbarHeight: 52.h,
      backgroundColor: Colors.transparent,
      systemOverlayStyle: const SystemUiOverlayStyle(
        statusBarBrightness: Brightness.light,
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        systemNavigationBarColor: Colors.white,
        systemNavigationBarIconBrightness: Brightness.light,
        systemNavigationBarDividerColor: Colors.transparent,
      ),
      titleTextStyle: TextStyle(
        fontFamily: AppTheme.fontFamily,
        fontSize: 18,
        fontWeight: FontWeight.w600,
        height: 1.33,
        letterSpacing: -0.18,
        color: Color(0xFF171717),
      ),
    ),
    colorScheme: const ColorScheme.light(
      primary: Color(0xFF394BF9),
    ),
    textTheme: TextTheme(
      headlineLarge: TextStyle(
        fontFamily: fontFamily,
        fontSize: 24.sp,
        fontWeight: FontWeight.w700,
        height: 1.2.h,
        letterSpacing: -0.24,
      ),
      headlineMedium: TextStyle(
        fontFamily: fontFamily,
        fontSize: 20.sp,
        fontWeight: FontWeight.w700,
        height: 1.2.h,
        letterSpacing: -0.2,
      ),
      headlineSmall: TextStyle(
        fontFamily: fontFamily,
        fontSize: 18.sp,
        fontWeight: FontWeight.w700,
        height: 1.2.h,
        letterSpacing: -0.18,
      ),
      labelLarge: TextStyle(
        fontFamily: fontFamily,
        fontSize: 16 * 1.sp,
        fontWeight: FontWeight.w600,
        height: 1.25 * 1.h,
      ),
      labelMedium: TextStyle(
        fontFamily: fontFamily,
        fontSize: 14.sp,
        fontWeight: FontWeight.w600,
        height: 1.287.h,
        letterSpacing: 0,
      ),
      labelSmall: TextStyle(
        fontFamily: fontFamily,
        fontSize: 12.sp,
        fontWeight: FontWeight.w600,
        height: 1.33.h,
        letterSpacing: -0.12,
      ),
      displayLarge: TextStyle(
        fontFamily: fontFamily,
        height: 1.h,
        fontSize: 48.sp,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.48,
      ),
      displayMedium: TextStyle(
        fontFamily: fontFamily,
        height: 1.2.h,
        fontSize: 40.sp,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.4,
      ),
    ),
    snackBarTheme: const SnackBarThemeData(
      elevation: 0,
      behavior: SnackBarBehavior.floating,
    ),
    pageTransitionsTheme: PageTransitionsTheme(
      builders: Map<TargetPlatform, PageTransitionsBuilder>.fromIterable(
        TargetPlatform.values,
        value: (_) => const CupertinoPageTransitionsBuilder(),
      ),
    ),
    dividerTheme: const DividerThemeData(
      thickness: 1,
      indent: 0,
      endIndent: 0,
      color: Color(0xFFF7F7F7),
    ),
    extensions: {
      FigmaTokens._lightTheme(),
      SnackBarStyle._lightTheme(),
    },
  );

  static final darkTheme = ThemeData(
    fontFamily: fontFamily,
    scaffoldBackgroundColor: Colors.black,
    textSelectionTheme: const TextSelectionThemeData(
      cursorColor: Colors.white,
    ),
    appBarTheme: AppBarTheme(
      scrolledUnderElevation: 0,
      toolbarHeight: 52.h,
      backgroundColor: Colors.transparent,
      systemOverlayStyle: const SystemUiOverlayStyle(
        statusBarBrightness: Brightness.dark,
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        systemNavigationBarColor: Colors.black,
        systemNavigationBarIconBrightness: Brightness.dark,
        systemNavigationBarDividerColor: Colors.transparent,
      ),
    ),
    colorScheme: const ColorScheme.light(
      primary: Color(0xFF394BF9),
    ),
    textTheme: TextTheme(
      headlineLarge: TextStyle(
        fontFamily: fontFamily,
        fontSize: 24.sp,
        fontWeight: FontWeight.w700,
        height: 1.2.h,
        letterSpacing: -0.24,
      ),
      labelLarge: TextStyle(
        fontFamily: fontFamily,
        fontSize: 16.sp,
        fontWeight: FontWeight.w600,
        height: 1.25.h,
      ),
      displayLarge: TextStyle(
        fontFamily: fontFamily,
        height: 1.h,
        fontSize: 48.sp,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.48,
      ),
    ),
    snackBarTheme: const SnackBarThemeData(
      elevation: 0,
      behavior: SnackBarBehavior.floating,
    ),
    pageTransitionsTheme: PageTransitionsTheme(
      builders: Map<TargetPlatform, PageTransitionsBuilder>.fromIterable(
        TargetPlatform.values,
        value: (_) => const CupertinoPageTransitionsBuilder(),
      ),
    ),
    extensions: {
      FigmaTokens._darkTheme(),
      SnackBarStyle._darkTheme(),
    },
  );
}
