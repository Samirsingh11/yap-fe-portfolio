part of 'app_theme.dart';

class SnackBarStyle extends ThemeExtension<SnackBarStyle> {
  final Color successBorderColor;
  final Color successTextColor;
  final Color successBackgroundColor;
  final Color errorBorderColor;
  final Color errorTextColor;
  final Color errorBackgroundColor;

  const SnackBarStyle._({
    required this.successBorderColor,
    required this.successTextColor,
    required this.successBackgroundColor,
    required this.errorBorderColor,
    required this.errorTextColor,
    required this.errorBackgroundColor,
  });

  factory SnackBarStyle._lightTheme() => const SnackBarStyle._(
        successBorderColor: Color(0xFFBBE2CE),
        successTextColor: Color(0xFF0B442D),
        successBackgroundColor: Color(0xFFEDF7F2),
        errorBorderColor: Color(0xFFF9D9D7),
        errorTextColor: Color(0xFFB32306),
        errorBackgroundColor: Color(0xFFFDF3F2),
      );

  factory SnackBarStyle._darkTheme() => const SnackBarStyle._(
        successBorderColor: Color(0xFF002919),
        successTextColor: Color(0xFFFFFFFF),
        successBackgroundColor: Color(0xFF002919),
        errorBorderColor: Color(0xFF470800),
        errorTextColor: Color(0xFFFFFFFF),
        errorBackgroundColor: Color(0xFF470800),
      );

  @override
  ThemeExtension<SnackBarStyle> copyWith({
    Color? successBorderColor,
    Color? successTextColor,
    Color? successBackgroundColor,
    Color? errorBorderColor,
    Color? errorTextColor,
    Color? errorBackgroundColor,
  }) =>
      SnackBarStyle._(
        successBorderColor: successBorderColor ?? this.successBorderColor,
        successTextColor: successTextColor ?? this.successTextColor,
        successBackgroundColor:
            successBackgroundColor ?? this.successBackgroundColor,
        errorBorderColor: errorBorderColor ?? this.errorBorderColor,
        errorTextColor: errorTextColor ?? this.errorTextColor,
        errorBackgroundColor: errorBackgroundColor ?? this.errorBackgroundColor,
      );

  @override
  ThemeExtension<SnackBarStyle> lerp(
      ThemeExtension<SnackBarStyle>? other, double t) {
    if (other is! SnackBarStyle) return this;

    return SnackBarStyle._(
      successBorderColor: Color.lerp(
        successBorderColor,
        other.successBorderColor,
        t,
      )!,
      successTextColor: Color.lerp(
        successTextColor,
        other.successTextColor,
        t,
      )!,
      successBackgroundColor: Color.lerp(
        successBackgroundColor,
        other.successBackgroundColor,
        t,
      )!,
      errorBorderColor: Color.lerp(
        errorBorderColor,
        other.errorBorderColor,
        t,
      )!,
      errorTextColor: Color.lerp(
        errorTextColor,
        other.errorTextColor,
        t,
      )!,
      errorBackgroundColor: Color.lerp(
        errorBackgroundColor,
        other.errorBackgroundColor,
        t,
      )!,
    );
  }
}
