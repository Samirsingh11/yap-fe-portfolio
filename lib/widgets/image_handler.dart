import 'dart:async';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:yap/theme/theme_extensions.dart';
import 'dart:io';

import 'package:yap/utils/constants.dart';
import 'package:yap/utils/generics.dart';
import 'package:yap/widgets/custom_svg_icon.dart';

class CustomImageHandler extends StatefulWidget {
  String? imageUrl;
  String? imagePath;
  final Uint8List? imageBuffer;

  final String? initials;
  final String? fullName;
  final double? width;
  final int fontSizeFor;
  final double? height;
  final TextStyle? initialsTextStyle;
  final Color? initialsBackgroundColor;
  final BoxShape shape;
  final double? borderRadius;
  final double? contentWidth;
  final int gradientNum;
  final Gradient? initialsBackgroundGradient;
  final double? contentHeight;
  final double imageContextFillRatio;
  final double initialsContextFillRatio;
  final double errorContextFillRatio;
  final bool? useBoxShadow;
  final int boxShadowNo;
  final double? initialsUpPaddingMultiplier;
  final int? imageLoadTimeMilis;
  final bool? toFitImage;

  static const double _defaultAspectRatio = Constants.minImageAspectRatio;
  static const String _errorPngPath = Constants.profilePicErrorPngPath;

  CustomImageHandler({
    Key? key,
    this.imageUrl,
    this.imagePath,
    this.initials,
    this.fullName,
    required this.fontSizeFor,
    this.imageBuffer,
    this.width,
    this.height,
    this.contentWidth,
    this.contentHeight,
    this.toFitImage,
    this.gradientNum = 1,
    this.initialsUpPaddingMultiplier,
    this.useBoxShadow = true,
    this.initialsTextStyle,
    this.boxShadowNo = 1,
    this.imageLoadTimeMilis,
    this.initialsBackgroundGradient,
    this.initialsBackgroundColor,
    this.shape = BoxShape.circle,
    this.borderRadius,
    this.imageContextFillRatio = 1.0,
    this.initialsContextFillRatio = 0.5,
    this.errorContextFillRatio = 1.0,
  }) : super(key: key);

  @override
  _CustomImageHandlerState createState() => _CustomImageHandlerState();
}

class _CustomImageHandlerState extends State<CustomImageHandler> {
  late double _currentContextFillRatio;
  bool _imageLoadFailed = false;
  bool _initialsDisplayed = false;

  double calculatedWidth = 0;
  double calculatedHeight = 0;
  double calculatedContentWidth = 0;
  double calculatedContentHeight = 0;

  Timer? _loadTimer;

  void _startLoadTimeout() {
    _loadTimer = Timer(
        Duration(
            milliseconds:
                widget.imageLoadTimeMilis ?? Constants.imgLoadTimeMilis), () {
      if (mounted) {
        setState(() {
          _imageLoadFailed = true;
          _currentContextFillRatio = widget.initialsContextFillRatio;
        });
      }
    });
  }

  void _cancelTimeout() {
    _loadTimer?.cancel();
  }

  @override
  void setState(VoidCallback fn) {
    if (mounted) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) super.setState(fn);
      });
    }
  }

  @override
  void initState() {
    super.initState();
    _currentContextFillRatio = widget.imageContextFillRatio;
    if (widget.imageUrl != null) {
      _startLoadTimeout();
    }
  }

  @override
  void dispose() {
    _cancelTimeout();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    calculatedWidth = widget.width ?? MediaQuery.of(context).size.width;
    calculatedHeight = widget.height ??
        calculatedWidth / CustomImageHandler._defaultAspectRatio;
    calculatedContentWidth =
        widget.contentWidth ?? calculatedWidth * _currentContextFillRatio;
    calculatedContentHeight =
        widget.contentHeight ?? calculatedHeight * _currentContextFillRatio;

    if (widget.imagePath?.contains('http') == true) {
      widget.imagePath = null;
    }
    if (widget.imageUrl?.contains('assets/') == true &&
        widget.imageUrl?.contains('http') == false) {
      widget.imageUrl = null;
    }

    return Container(
      width: calculatedWidth,
      height: calculatedHeight,
      decoration: BoxDecoration(
        shape: widget.shape,
        borderRadius: widget.shape == BoxShape.rectangle
            ? BorderRadius.circular(widget.borderRadius ?? 15.sp)
            : null,
      ),
      child: Center(
        child: ClipRRect(
          borderRadius: widget.shape == BoxShape.rectangle
              ? BorderRadius.circular(widget.borderRadius ?? 15.sp)
              : BorderRadius.circular(calculatedWidth / 2),
          child: SizedBox(
            width: calculatedWidth,
            height: calculatedHeight,
            child: _buildContent(calculatedWidth, calculatedHeight),
          ),
        ),
      ),
    );
  }

  Widget _buildContent(double width, double height) {
    if (widget.imageBuffer != null && !_imageLoadFailed) {
      return _buildImageFromBuffer(width, height);
    } else if (widget.imageUrl != null && !_imageLoadFailed) {
      return _buildCachedNetworkImage(width, height);
    } else if (widget.imagePath != null && !_imageLoadFailed) {
      return _buildLocalImage(width, height);
    } else if ((widget.initials != null || widget.fullName != null) &&
        !_initialsDisplayed) {
      return _buildInitialsWidget(width, height);
    } else {
      return _buildErrorWidget(width, height);
    }
  }

  Widget _buildImageFromBuffer(double width, double height) {
    return Image.memory(
      widget.imageBuffer!,
      width: width,
      height: height,
      fit: widget.toFitImage == true ? BoxFit.contain : BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        setState(() {
          _imageLoadFailed = true;
          _currentContextFillRatio = widget.initialsContextFillRatio;
        });
        return _buildInitialsWidget(width, height);
      },
    );
  }

  Widget _buildCachedNetworkImage(double width, double height) {
    final String cacheKey = _getCacheKey(widget.imageUrl!);
    return CachedNetworkImage(
      cacheKey: cacheKey,
      imageUrl: widget.imageUrl!,
      width: width,
      height: height,
      fit: widget.toFitImage == true ? BoxFit.contain : BoxFit.cover,
      fadeInDuration: const Duration(milliseconds: 300),
      fadeOutDuration: const Duration(milliseconds: 300),
      placeholderFadeInDuration: const Duration(milliseconds: 300),
      progressIndicatorBuilder: (context, url, downloadProgress) =>
          _buildProgressIndicator(width, height, downloadProgress),
      errorWidget: (context, url, error) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            setState(() {
              _imageLoadFailed = true;
              _currentContextFillRatio = widget.initialsContextFillRatio;
            });
          }
        });
        return _buildInitialsWidget(width, height);
      },
      imageBuilder: (context, imageProvider) {
        _cancelTimeout();
        return Image(
            image: imageProvider,
            fit: widget.toFitImage == true ? BoxFit.contain : BoxFit.cover);
      },
    );
  }

  Widget _buildProgressIndicator(
      double width, double height, DownloadProgress? downloadProgress) {
    return Container(
      width: width,
      height: height,
      color: Colors.transparent,
      child: Center(
        child: CircularProgressIndicator(
          value: downloadProgress?.progress,
        ),
      ),
    );
  }

  Widget _buildLocalImage(double width, double height) {
    final extension = widget.imagePath!.split('.').last.toLowerCase();
    if (extension == 'svg') {
      return SvgPicture.asset(
        widget.imagePath!,
        width: width,
        height: height,
        fit: widget.toFitImage == true
            ? BoxFit.contain
            : widget.toFitImage == true
                ? BoxFit.contain
                : BoxFit.cover,
      );
    } else {
      return Image.asset(
        widget.imagePath!,
        width: width,
        height: height,
        fit: widget.toFitImage == true ? BoxFit.contain : BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          setState(() {
            _imageLoadFailed = true;
            _currentContextFillRatio = widget.initialsContextFillRatio;
          });
          return _buildInitialsWidget(width, height);
        },
      );
    }
  }

  Gradient _getDefaultGradient(int gradientNum) {
    final allColors = Constants.initialsColorsBackgroundGradient;

    List<Color> presentColor;

    try {
      presentColor = allColors[gradientNum];
    } catch (e) {
      presentColor = allColors[0];
    }

    return LinearGradient(
      begin: Alignment(0, -1),
      end: Alignment(0, 1),
      colors: presentColor,
    );
  }

  List<BoxShadow> _getDefaultBoxShadow(int num) {
    switch (num) {
      case 1:
        return [
          BoxShadow(
            color: const Color(0xFF000000).withOpacity(0.25),
            offset: const Offset(0, -4),
            blurRadius: 10.3,
            spreadRadius: 0,
          ),
        ];

      default:
        return [
          BoxShadow(
            color: const Color(0xFF000000).withOpacity(0.25),
            offset: const Offset(0, -4),
            blurRadius: 10.3,
            spreadRadius: 0,
          ),
        ];
    }
  }

  TextStyle getTextStyleFromWidgetSize() {
    switch (widget.fontSizeFor) {
      case 76:
        return context.textTheme.kalam76!
            .copyWith(color: context.tokens.staticWhite);
      case 64:
        return context.textTheme.kalam64!
            .copyWith(color: context.tokens.staticWhite);
      case 48:
        return context.textTheme.kalam48!
            .copyWith(color: context.tokens.staticWhite);
      case 40:
        return context.textTheme.kalam40!
            .copyWith(color: context.tokens.staticWhite);
      case 36:
        return context.textTheme.kalam36!
            .copyWith(color: context.tokens.staticWhite);
      case 148:
        return context.textTheme.kalamBig!
            .copyWith(color: context.tokens.contentPrimaryColor);
      case 104:
        return context.textTheme.kalam104!
            .copyWith(color: context.tokens.contentPrimaryColor);
      default:
        return context.textTheme.kalam36!
            .copyWith(color: context.tokens.staticWhite);
    }
  }

  Widget _buildInitialsWidget(double width, double height) {
    final String displayInitials =
        widget.initials ?? _getInitialsFromFullName(widget.fullName ?? '');
    if (displayInitials.isEmpty) {
      setState(() {
        _initialsDisplayed = true;
        _currentContextFillRatio = widget.errorContextFillRatio;
      });
      return _buildErrorWidget(width, height);
    }
    return Container(
      width: calculatedContentWidth,
      height: calculatedContentHeight,
      decoration: BoxDecoration(
        shape: widget.shape,
        color: widget.initialsBackgroundGradient == null
            ? widget.initialsBackgroundColor
            : null,
        gradient: widget.initialsBackgroundColor != null
            ? null
            : widget.initialsBackgroundGradient ??
                _getDefaultGradient(widget.gradientNum),
      ),
      foregroundDecoration:
          widget.initialsBackgroundColor != null || widget.useBoxShadow != true
              ? null
              : BoxDecoration(
                  shape: widget.shape,
                  gradient: RadialGradient(
                    colors: [
                      Colors.transparent,
                      Color(0xff000000).withOpacity(0.25),
                    ],
                    stops: [0.3, 0.6],
                    radius: 1.r,
                    center: Alignment.center,
                  ),
                ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          SizedBox(
            height: height *
                (widget.initialsUpPaddingMultiplier ??
                    getUpperPaddingScalMultiplier()),
          ),
          Text(
            displayInitials.toUpperCase(),
            style: widget.initialsTextStyle ?? getTextStyleFromWidgetSize(),
            textAlign: TextAlign.center,
          )
        ],
      ),
    );
  }

  double getUpperPaddingScalMultiplier() {
    switch (widget.fontSizeFor) {
      case 40:
        return 0.325 + 0.0286;
      case 36:
        return (12 / 36) + 0.029333;
      default:
        return 0.34;
    }
  }

  Widget _buildErrorWidget(double width, double height) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: const Color(0xFFFFFFFF),
        shape: BoxShape.circle,
        border: Border.all(
          color: const Color(0xFFEDEDED),
          width: 1.11.w,
        ),
      ),
      child: ClipOval(
        child: Center(
          child: Image.asset(
            CustomImageHandler._errorPngPath,
            width: width,
            height: height,
          ),
        ),
      ),
    );
  }

  Widget _buildPlaceholder(double width, double height) {
    return Container(
      width: width,
      height: height,
      color: Colors.grey[300],
    );
  }

  String _getCacheKey(String url) {
    final uri = Uri.parse(url);
    return uri.replace(queryParameters: {}).toString();
  }

  String _getInitialsFromFullName(String fullName) {
    final nameParts = [];
    fullName.split(' ').forEach((ele) {
      if (!isNullOrBlank(ele)) nameParts.add(ele);
    });
    if (nameParts.length > 1) {
      return '${nameParts[0][0]}${nameParts[1][0]}';
    } else if (nameParts.isNotEmpty) {
      return nameParts[0][0];
    }
    return '';
  }
}
