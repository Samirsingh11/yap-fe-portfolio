part of 'app_theme.dart';

class FigmaTokens extends ThemeExtension<FigmaTokens> {
  const FigmaTokens._({
    required this.contentPrimaryColor,
    required this.contentTertiaryColor,
    required this.contentAccentColor,
    required this.contentDisabledColor,
    required this.contentTagColor,
    required this.surfaceSecondaryColor,
  })  : staticWhite = const Color(0xFFFFFFFF),
        staticBlack = const Color(0xFF000000);

  // content
  final Color contentPrimaryColor;
  final Color contentTertiaryColor;
  final Color contentAccentColor;
  final Color contentDisabledColor;
  final Color contentTagColor;

  // surface
  final Color surfaceSecondaryColor;

  // static
  final Color staticWhite;
  final Color staticBlack;

  factory FigmaTokens._lightTheme() => const FigmaTokens._(
        contentPrimaryColor: Color(0xFF171717),
        contentTertiaryColor: Color(0xFF717171),
        contentAccentColor: Color(0xFF394BF9),
        contentDisabledColor: Color(0xFFDDDDDD),
        contentTagColor: Color(0xFF2495E0),
        surfaceSecondaryColor: Color(0xFFF7F7F7),
      );

  factory FigmaTokens._darkTheme() => FigmaTokens._lightTheme();

  @override
  ThemeExtension<FigmaTokens> copyWith({
    Color? contentPrimaryColor,
    Color? contentTertiaryColor,
    Color? contentAccentColor,
    Color? contentDisabledColor,
    Color? surfaceSecondaryColor,
  }) {
    return FigmaTokens._(
      contentPrimaryColor: contentPrimaryColor ?? this.contentPrimaryColor,
      contentTertiaryColor: contentTertiaryColor ?? this.contentTertiaryColor,
      contentAccentColor: contentAccentColor ?? this.contentAccentColor,
      contentDisabledColor: contentDisabledColor ?? this.contentDisabledColor,
      contentTagColor: contentTagColor ?? this.contentTagColor,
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
      contentTertiaryColor: Color.lerp(
        contentTertiaryColor,
        other.contentTertiaryColor,
        t,
      )!,
      contentAccentColor: Color.lerp(
        contentAccentColor,
        other.contentAccentColor,
        t,
      )!,
      contentDisabledColor: Color.lerp(
        contentDisabledColor,
        other.contentDisabledColor,
        t,
      )!,
      contentTagColor: Color.lerp(
        contentTagColor,
        other.contentTagColor,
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
