import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:yap/theme/theme_extensions.dart';
import 'package:yap/utils/constants.dart';
import 'package:yap/utils/generics.dart';
import 'package:yap/widgets/custom_shimmer.dart';
import 'package:yap/widgets/custom_svg_icon.dart';

class CustomCachedNetworkImage extends StatefulWidget {
  final String? url;
  final String? name;
  final String? cacheKey;
  final double? borderRadius;
  final double? width;
  final bool? notApplyGradientToInitials;
  final double? height;
  final double? padding;
  final double? loaderHeight;
  final String? initials;
  final bool zoomToFit;
  final bool isLoadingOverrideIfError;
  final VoidCallback? onError;
  final bool isCircle;
  final Alignment alignment;
  final double errorIconPadding;
  final String? errorSvgPath;
  final String? errorIconPath;
  final String? characterInitial;
  final double? characterFontSize;
  final Widget Function(BuildContext)? loaderBuilderOverride;
  final Widget Function(BuildContext)? errorBuilderOverride;
  final Color? placeholderBgColor;
  final TextStyle? placeholderInitialsTextStyle;
  final bool? lateInituseCachedImage;
  final Color? errorColor;

  const CustomCachedNetworkImage({
    super.key,
    required this.url,
    this.name,
    this.width,
    this.height,
    this.onError,
    this.cacheKey,
    this.loaderHeight,
    this.notApplyGradientToInitials,
    this.isCircle = false,
    this.errorIconPadding = 10,
    this.errorSvgPath,
    this.errorBuilderOverride,
    this.loaderBuilderOverride,
    this.isLoadingOverrideIfError = false,
    this.zoomToFit = true,
    this.borderRadius,
    this.initials,
    this.alignment = Alignment.center,
    this.padding,
    this.placeholderBgColor,
    this.placeholderInitialsTextStyle,
    this.lateInituseCachedImage,
    this.errorColor,
    this.errorIconPath,
    this.characterInitial,
    this.characterFontSize,
  });

  static void initializeLogLevel() {
    if (kDebugMode && !Constants.isDevApp) {
      CachedNetworkImage.logLevel = CacheManagerLogLevel.debug;
    } else {
      CachedNetworkImage.logLevel = CacheManagerLogLevel.none;
    }
  }

  @override
  State<CustomCachedNetworkImage> createState() =>
      _CustomCachedNetworkImageState();
}

class _CustomCachedNetworkImageState extends State<CustomCachedNetworkImage> {
  double? width;
  double? loaderHeight;
  bool _hasError = false;

  String? get cacheKey {
    if (widget.cacheKey != null) return widget.cacheKey;

    if (widget.url != null) {
      final qIdx = widget.url!.lastIndexOf('?');
      if (qIdx != -1) return widget.url!.substring(0, qIdx);
    }

    return widget.url;
  }

  static final _errorCallbackKeys = <String?>{};

  static bool _validateName(String data) {
    final list = data.split('');
    if (list.isNotEmpty) {
      final ascii = list[0].toLowerCase().codeUnitAt(0);
      return ascii >= 97 && ascii <= 122;
    }

    return false;
  }

  bool get _isNameNotValid {
    if (!isNullOrBlank(widget.initials)) return false;

    if (isNullOrBlank(widget.name)) return true;

    final initials = _getInitials();
    if (isNullOrBlank(initials)) return true;

    return !_validateName(initials);
  }

  String _getInitials() {
    if (!isNullOrBlank(widget.initials)) return widget.initials!;
    String initials = getInitials(widget.name!).trim();
    if (initials.length > 1) {
      final asciiIdx1 = initials[1].toLowerCase().codeUnitAt(0);
      final isIdx1Valid = asciiIdx1 >= 97 && asciiIdx1 <= 122;

      initials = '${initials[0]}${isIdx1Valid ? initials[1] : ''}';
    }
    return initials;
  }

  @override
  void initState() {
    width = widget.width;
    loaderHeight = widget.loaderHeight;
    super.initState();
  }

  @override
  void didUpdateWidget(CustomCachedNetworkImage oldWidget) {
    super.didUpdateWidget(oldWidget);

    if ((widget.lateInituseCachedImage ??
            Constants.lateInitclearMemoryCacheOnImageLoadError) &&
        oldWidget.url != widget.url &&
        _hasError) {
      _hasError = false;

      imageCache.clear();
      imageCache.clearLiveImages();
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    if (width == double.infinity) width = size.width;

    if (width != null) {
      loaderHeight ??= Constants.minImageAspectRatio * width!;
    }

    final fit = widget.zoomToFit ? BoxFit.fill : null;

    Widget loaderBuilder(BuildContext context) {
      return SizedBox(
        height: widget.height ?? loaderHeight,
        child: widget.loaderBuilderOverride?.call(context) ??
            CustomShimmer(
              isLoading: true,
              child: _placeholder(context, isLoading: true),
            ),
      );
    }

    Widget errorBuilder(BuildContext context) {
      if (widget.isLoadingOverrideIfError) {
        return loaderBuilder(context);
      }

      if (cacheKey != null && !_errorCallbackKeys.contains(cacheKey)) {
        widget.onError?.call();
        _errorCallbackKeys.add(cacheKey);

        return loaderBuilder(context);
      }

      _hasError = true;

      return widget.errorBuilderOverride?.call(context) ??
          _placeholder(context);
    }

    return SizedBox(
      height: widget.height,
      width: width,
      child: Container(
        clipBehavior: Clip.hardEdge,
        margin: EdgeInsets.all(widget.padding ?? 0),
        decoration: BoxDecoration(
          borderRadius: widget.isCircle
              ? null
              : widget.borderRadius == null
                  ? null
                  : BorderRadius.circular(widget.borderRadius!),
          shape: widget.isCircle
              ? (widget.url == null && widget.errorIconPath != null)
                  ? BoxShape.rectangle
                  : BoxShape.circle
              : BoxShape.rectangle,
        ),
        child: widget.url == null
            ? _placeholder(context,
                color: widget.placeholderBgColor,
                style: widget.placeholderInitialsTextStyle)
            : widget.lateInituseCachedImage ?? Constants.lateInituseCachedImage
                ? CachedNetworkImage(
                    key: _hasError ? ValueKey(widget.url) : null,
                    imageUrl: widget.url!,
                    fit: fit,
                    cacheKey: cacheKey,
                    fadeInDuration: Duration.zero,
                    fadeOutDuration: Duration.zero,
                    placeholderFadeInDuration: Duration.zero,
                    alignment: widget.alignment,
                    placeholder: (context, _) => loaderBuilder(context),
                    errorWidget: (context, __, ___) => errorBuilder(context),
                  )
                : Image.network(
                    widget.url!,
                    fit: fit,
                    alignment: widget.alignment,
                    height: widget.height,
                    width: width,
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;

                      return loaderBuilder(context);
                    },
                    errorBuilder: (context, __, ___) => errorBuilder(context),
                  ),
      ),
    );
  }

  Widget _placeholder(
    BuildContext context, {
    bool isLoading = false,
    Color? color,
    TextStyle? style,
  }) {
    return widget.errorIconPath != null
        ? Container(
            height: widget.height ?? loaderHeight,
            width: width,
            decoration: BoxDecoration(
                image: DecorationImage(
                    image: AssetImage(widget.errorIconPath!),
                    fit: BoxFit.contain)),
            child: Center(
              child: Text(
                widget.characterInitial!.toUpperCase(),
                style: context.textTheme.displayLarge?.copyWith(
                  fontWeight: FontWeight.w500,
                  fontSize: widget.characterFontSize,
                  color: const Color(0xFF2495E0),
                ),
              ),
            ),
          )
        : Container(
            decoration: BoxDecoration(
              shape: widget.isCircle ? BoxShape.circle : BoxShape.rectangle,
              gradient: widget.notApplyGradientToInitials != true
                  ? const LinearGradient(
                      begin: Alignment(0.00, -1.00),
                      end: Alignment(0, 1),
                      colors: [
                        Color(0xFFAB59EC),
                        Color(0xFFDA5F6E),
                      ],
                    )
                  : null,
              color: widget.notApplyGradientToInitials == true
                  ? context.tokens.surfaceSecondaryColor
                  : null,
            ),
            height: widget.height,
            width: width,
            padding:
                widget.padding == null ? null : EdgeInsets.all(widget.padding!),
            alignment: Alignment.center,
            child: FittedBox(
              child: Padding(
                padding: const EdgeInsets.all(12.5),
                child: isLoading
                    ? const SizedBox.shrink()
                    : _isNameNotValid
                        ? _placeholderImage()
                        : Text(
                            _getInitials().toUpperCase(),
                            style: style ??
                                context.textTheme.kalamBig?.copyWith(
                                  letterSpacing: 0,
                                  fontSize:
                                      widget.notApplyGradientToInitials == true
                                          ? 48
                                          : 32,
                                  color: widget.notApplyGradientToInitials ==
                                          true
                                      ? context.tokens.contentPrimaryColor
                                      : Theme.of(context).colorScheme.onPrimary,
                                ),
                          ),
              ),
            ),
          );
  }

  Widget _placeholderImage() {
    final errorSvgPath = widget.errorSvgPath ?? 'assets/icons/app_logo.svg';

    return Padding(
      padding: EdgeInsets.all(widget.errorIconPadding),
      child: CustomSvgIcon(
        errorSvgPath,
        height: widget.height ?? loaderHeight,
        width: width,
        color: context.tokens.contentTertiaryColor,
      ),
    );
  }
}
