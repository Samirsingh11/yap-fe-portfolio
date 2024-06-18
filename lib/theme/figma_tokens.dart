part of 'app_theme.dart';

class FigmaTokens extends ThemeExtension<FigmaTokens> {
  const FigmaTokens._({
    required this.contentPrimaryColor,
    required this.contentDisabledColor,
    required this.surfaceSecondaryColor,
  })  : staticWhite = const Color(0xFFFFFFFF),
        staticBlack = const Color(0xFF000000);

  // content
  final Color contentPrimaryColor;
  final Color contentDisabledColor;

  // surface
  final Color surfaceSecondaryColor;

  // static
  final Color staticWhite;
  final Color staticBlack;

  factory FigmaTokens._lightTheme() => const FigmaTokens._(
        contentPrimaryColor: Color(0xFF171717),
        contentDisabledColor: Color(0xFFDDDDDD),
        surfaceSecondaryColor: Color(0xFFF7F7F7),
      );

  factory FigmaTokens._darkTheme() => FigmaTokens._lightTheme();

  @override
  ThemeExtension<FigmaTokens> copyWith({
    Color? contentPrimaryColor,
    Color? contentDisabledColor,
    Color? surfaceSecondaryColor,
  }) {
    return FigmaTokens._(
      contentPrimaryColor: contentPrimaryColor ?? this.contentPrimaryColor,
      contentDisabledColor: contentDisabledColor ?? this.contentDisabledColor,
      surfaceSecondaryColor:
          surfaceSecondaryColor ?? this.surfaceSecondaryColor,
    );
  }

  @override
  ThemeExtension<FigmaTokens> lerp(
    covariant ThemeExtension<FigmaTokens>? other,
    double t,
  ) {
    if (other is! FigmaTokens) return this;

    return FigmaTokens._(
      contentPrimaryColor: Color.lerp(
        contentPrimaryColor,
        other.contentPrimaryColor,
        t,
      )!,
      contentDisabledColor: Color.lerp(
        contentDisabledColor,
        other.contentDisabledColor,
        t,
      )!,
      surfaceSecondaryColor: Color.lerp(
        surfaceSecondaryColor,
        other.surfaceSecondaryColor,
        t,
      )!,
    );
  }
}
