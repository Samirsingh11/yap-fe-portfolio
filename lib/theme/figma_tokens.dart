part of 'app_theme.dart';

class FigmaTokens extends ThemeExtension<FigmaTokens> {
  const FigmaTokens._({
    required this.contentPrimaryColor,
    required this.contentTertiaryColor,
    required this.contentAccentColor,
    required this.contentDisabledColor,
    required this.contentTagColor,
    required this.surfaceSecondaryColor,
    required this.borderPrimary,
    required this.shimmerBaseColor,
    required this.shimmerHighlightColor,
    required this.placeholderBgColor,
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

  // border
  final Color borderPrimary;

  // shimmer
  final Color shimmerBaseColor;
  final Color shimmerHighlightColor;

  // random
  final Color placeholderBgColor;

  factory FigmaTokens._lightTheme() => const FigmaTokens._(
        contentPrimaryColor: Color(0xFF171717),
        contentTertiaryColor: Color(0xFF717171),
        contentAccentColor: Color(0xFF394BF9),
        contentDisabledColor: Color(0xFFDDDDDD),
        contentTagColor: Color(0xFF2495E0),
        surfaceSecondaryColor: Color(0xFFF7F7F7),
        borderPrimary: Color(0xFFF7F7F7),
        shimmerBaseColor: Color(0xFFF4F4F4),
        shimmerHighlightColor: Colors.white,
        placeholderBgColor: Color(0xFFF7F7F7),
      );

  factory FigmaTokens._darkTheme() => FigmaTokens._lightTheme();

  @override
  ThemeExtension<FigmaTokens> copyWith({
    Color? contentPrimaryColor,
    Color? contentTertiaryColor,
    Color? contentAccentColor,
    Color? contentDisabledColor,
    Color? contentTagColor,
    Color? surfaceSecondaryColor,
    Color? borderPrimary,
    Color? shimmerBaseColor,
    Color? shimmerHighlightColor,
    Color? placeholderBgColor,
  }) {
    return FigmaTokens._(
      contentPrimaryColor: contentPrimaryColor ?? this.contentPrimaryColor,
      contentTertiaryColor: contentTertiaryColor ?? this.contentTertiaryColor,
      contentAccentColor: contentAccentColor ?? this.contentAccentColor,
      contentDisabledColor: contentDisabledColor ?? this.contentDisabledColor,
      contentTagColor: contentTagColor ?? this.contentTagColor,
      surfaceSecondaryColor:
          surfaceSecondaryColor ?? this.surfaceSecondaryColor,
      borderPrimary: borderPrimary ?? this.borderPrimary,
      shimmerBaseColor: shimmerBaseColor ?? this.shimmerBaseColor,
      shimmerHighlightColor:
          shimmerHighlightColor ?? this.shimmerHighlightColor,
      placeholderBgColor: placeholderBgColor ?? this.placeholderBgColor,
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
      borderPrimary: Color.lerp(
        borderPrimary,
        other.borderPrimary,
        t,
      )!,
      shimmerBaseColor: Color.lerp(
        shimmerBaseColor,
        other.shimmerBaseColor,
        t,
      )!,
      shimmerHighlightColor: Color.lerp(
        shimmerHighlightColor,
        other.shimmerHighlightColor,
        t,
      )!,
      placeholderBgColor: Color.lerp(
        placeholderBgColor,
        other.placeholderBgColor,
        t,
      )!,
    );
  }
}
