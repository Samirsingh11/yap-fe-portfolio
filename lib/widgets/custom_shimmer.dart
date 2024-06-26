import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import 'package:yap/theme/theme_extensions.dart';

/// A custom widget for displaying a shimmer effect while content is loading.
class CustomShimmer extends StatelessWidget {
  /// Creates a shimmer widget while loading content.
  const CustomShimmer({
    super.key,
    this.isLoading = true,
    required this.child,
  });

  final bool isLoading;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Shimmer.fromColors(
        baseColor: context.tokens.shimmerBaseColor,
        highlightColor: context.tokens.shimmerHighlightColor,
        period: const Duration(milliseconds: 500),
        direction: ShimmerDirection.ltr,
        child: child,
      );
    } else {
      return child;
    }
  }
}
