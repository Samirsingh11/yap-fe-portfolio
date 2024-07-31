part of 'app_theme.dart';

class FigmaTokens extends ThemeExtension<FigmaTokens> {
  const FigmaTokens._({
    required this.contentPrimaryColor,
    required this.contentPrimaryInvertedColor,
    required this.contentTertiaryColor,
    required this.contentAccentColor,
    required this.contentDisabledColor,
    required this.contentTagColor,
    required this.contentDangerColor,
    required this.surfacePrimaryColor,
    required this.surfacePrimaryInvertedColor,
    required this.surfaceSecondaryColor,
    required this.surfaceTertiaryColor,
    required this.neutral700,
    required this.neutral400,
    required this.borderPrimary,
    required this.borderSecondary,
    required this.shimmerBaseColor,
    required this.shimmerHighlightColor,
    required this.placeholderBgColor,
    required this.unreadInboxColor,
  })  : staticWhite = const Color(0xFFFFFFFF),
        staticBlack = const Color(0xFF000000);

  // content
  final Color contentPrimaryColor;
  final Color contentPrimaryInvertedColor;
  final Color contentTertiaryColor;
  final Color contentAccentColor;
  final Color contentDisabledColor;
  final Color contentTagColor;
  final Color contentDangerColor;

  // surface
  final Color surfacePrimaryColor;
  final Color surfacePrimaryInvertedColor;
  final Color surfaceSecondaryColor;
  final Color surfaceTertiaryColor;

  // static
  final Color staticWhite;
  final Color staticBlack;

  // neutral
  final Color neutral700;
  final Color neutral400;

  // border
  final Color borderPrimary;
  final Color borderSecondary;

  // shimmer
  final Color shimmerBaseColor;
  final Color shimmerHighlightColor;

  // random
  final Color placeholderBgColor;
  final Color unreadInboxColor;

  factory FigmaTokens._lightTheme() => const FigmaTokens._(
        contentPrimaryColor: Color(0xFF171717),
        contentPrimaryInvertedColor: Color(0xFFFFFFFF),
        contentTertiaryColor: Color(0xFF717171),
        contentAccentColor: Color(0xFF394BF9),
        contentDisabledColor: Color(0xFFDDDDDD),
        contentTagColor: Color(0xFF2495E0),
        contentDangerColor: Color(0xFFDC2626),
        surfacePrimaryColor: Color(0xFFFFFFFF),
        surfacePrimaryInvertedColor: Color(0xFF171717),
        surfaceSecondaryColor: Color(0xFFF7F7F7),
        surfaceTertiaryColor: Color(0xFFDDDDDD),
        neutral700: Color(0xFF404040),
        neutral400: Color(0xFFACACAC),
        borderPrimary: Color(0xFFF7F7F7),
        borderSecondary: Color(0xFFEDEDED),
        shimmerBaseColor: Color(0xFFF4F4F4),
        shimmerHighlightColor: Colors.white,
        placeholderBgColor: Color(0xFFF7F7F7),
        unreadInboxColor: Color(0xFFDC2804),
      );

  factory FigmaTokens._darkTheme() => const FigmaTokens._(
        contentPrimaryColor: Color(0xFFFFFFFF), // updated
        contentPrimaryInvertedColor: Color(0xFFFFFFFF),
        contentDangerColor: Color(0xFFDC2626),
        borderSecondary: Color(0xFFEDEDED),
        neutral700: Color(0xFF404040),
        neutral400: Color(0xFFACACAC),
        contentTertiaryColor: Color(0xFF9B9B9B), // updated
        contentAccentColor: Color(0xFF394BF9),
        contentDisabledColor: Color(0xFFDDDDDD),
        contentTagColor: Color(0xFF2495E0),
        surfacePrimaryColor: Color(0xFFFFFFFF),
        surfacePrimaryInvertedColor: Color(0xFF171717),
        surfaceSecondaryColor: Color(0xFF222222), // updated
        surfaceTertiaryColor: Color(0xFFDDDDDD),
        borderPrimary: Color(0xFFF7F7F7),
        shimmerBaseColor: Color(0xFFF4F4F4),
        shimmerHighlightColor: Colors.white,
        placeholderBgColor: Color(0xFFF7F7F7),
        unreadInboxColor: Color(0xFFDC2804),
      );

  @override
  ThemeExtension<FigmaTokens> copyWith({
    Color? contentPrimaryColor,
    Color? contentPrimaryInvertedColor,
    Color? contentTertiaryColor,
    Color? contentAccentColor,
    Color? contentDisabledColor,
    Color? contentTagColor,
    Color? contentDangerColor,
    Color? surfacePrimaryColor,
    Color? surfacePrimaryInvertedColor,
    Color? surfaceSecondaryColor,
    Color? surfaceTertiaryColor,
    Color? neutral700,
    Color? neutral400,
    Color? borderPrimary,
    Color? borderSecondary,
    Color? shimmerBaseColor,
    Color? shimmerHighlightColor,
    Color? placeholderBgColor,
    Color? unreadInboxColor,
  }) {
    return FigmaTokens._(
      contentPrimaryColor: contentPrimaryColor ?? this.contentPrimaryColor,
      contentPrimaryInvertedColor:
          contentPrimaryInvertedColor ?? this.contentPrimaryInvertedColor,
      contentTertiaryColor: contentTertiaryColor ?? this.contentTertiaryColor,
      contentAccentColor: contentAccentColor ?? this.contentAccentColor,
      contentDisabledColor: contentDisabledColor ?? this.contentDisabledColor,
      contentTagColor: contentTagColor ?? this.contentTagColor,
      contentDangerColor: contentDangerColor ?? this.contentDangerColor,
      surfacePrimaryColor: surfacePrimaryColor ?? this.surfacePrimaryColor,
      surfacePrimaryInvertedColor:
          surfacePrimaryInvertedColor ?? this.surfacePrimaryInvertedColor,
      surfaceSecondaryColor:
          surfaceSecondaryColor ?? this.surfaceSecondaryColor,
      surfaceTertiaryColor: surfaceTertiaryColor ?? this.surfaceTertiaryColor,
      neutral700: neutral700 ?? this.neutral700,
      neutral400: neutral400 ?? this.neutral400,
      borderPrimary: borderPrimary ?? this.borderPrimary,
      borderSecondary: borderSecondary ?? this.borderSecondary,
      shimmerBaseColor: shimmerBaseColor ?? this.shimmerBaseColor,
      shimmerHighlightColor:
          shimmerHighlightColor ?? this.shimmerHighlightColor,
      placeholderBgColor: placeholderBgColor ?? this.placeholderBgColor,
      unreadInboxColor: unreadInboxColor ?? this.unreadInboxColor,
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
      contentPrimaryInvertedColor: Color.lerp(
        contentPrimaryInvertedColor,
        other.contentPrimaryInvertedColor,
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
      contentDangerColor: Color.lerp(
        contentDangerColor,
        other.contentDangerColor,
        t,
      )!,
      surfacePrimaryColor: Color.lerp(
        surfacePrimaryColor,
        other.surfacePrimaryColor,
        t,
      )!,
      surfacePrimaryInvertedColor: Color.lerp(
        surfacePrimaryInvertedColor,
        other.surfacePrimaryInvertedColor,
        t,
      )!,
      surfaceSecondaryColor: Color.lerp(
        surfaceSecondaryColor,
        other.surfaceSecondaryColor,
        t,
      )!,
      surfaceTertiaryColor: Color.lerp(
        surfaceTertiaryColor,
        other.surfaceTertiaryColor,
        t,
      )!,
      neutral700: Color.lerp(
        neutral700,
        other.neutral700,
        t,
      )!,
      neutral400: Color.lerp(
        neutral400,
        other.neutral400,
        t,
      )!,
      borderPrimary: Color.lerp(
        borderPrimary,
        other.borderPrimary,
        t,
      )!,
      borderSecondary: Color.lerp(
        borderSecondary,
        other.borderSecondary,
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
      unreadInboxColor: Color.lerp(
        unreadInboxColor,
        other.unreadInboxColor,
        t,
      )!,
    );
  }
}
