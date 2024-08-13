import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import 'package:yap/theme/theme_extensions.dart';

/// A custom widget for displaying a shimmer effect while content is loading.
class CustomShimmer extends StatelessWidget {
  /// Creates a shimmer widget while loading content.
  const CustomShimmer({
    super.key,
    this.isLoading = true,
    this.baseColor,
    this.highlightColor,
    required this.child,
  });

  final Color? baseColor;
  final bool isLoading;
  final Color? highlightColor;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!isLoading) {
      return child;
    }

    return _buildShimmer(context, child, 0);
  }

  Widget _buildShimmer(BuildContext context, Widget widget, int level) {
    if (level > 3) {
      return widget;
    }

    // if (_hasShimmerChild(widget)) {
    //   return widget;
    // }

    return Shimmer.fromColors(
      baseColor: baseColor ?? context.tokens.shimmerBaseColor,
      highlightColor: highlightColor ?? context.tokens.shimmerHighlightColor,
      period: const Duration(milliseconds: 500),
      direction: ShimmerDirection.ltr,
      child: _buildShimmerChild(widget, context, level),
    );
  }

  bool _hasShimmerChild(Widget widget) {
    if (widget is MultiChildRenderObjectWidget) {
      final multiChildWidget = widget as MultiChildRenderObjectWidget;
      final children = (multiChildWidget as dynamic).children as List<Widget>;
      return children.any((child) => child is Shimmer);
    }
    return false;
  }

  Widget _buildShimmerChild(Widget widget, BuildContext context, int level) {
    if (widget is MultiChildRenderObjectWidget) {
      final multiChildWidget = widget as MultiChildRenderObjectWidget;
      final children = (multiChildWidget as dynamic).children as List<Widget>;

      final shimmeredChildren = children
          .map((child) => _buildShimmer(context, child, level + 1))
          .toList();

      return _rebuildWithShimmeredChildren(multiChildWidget, shimmeredChildren);
    } else {
      return widget;
    }
  }

  Widget _rebuildWithShimmeredChildren(
    MultiChildRenderObjectWidget widget,
    List<Widget> shimmeredChildren,
  ) {
    if (widget is Column) {
      return Column(
        key: widget.key,
        mainAxisAlignment: widget.mainAxisAlignment,
        crossAxisAlignment: widget.crossAxisAlignment,
        mainAxisSize: widget.mainAxisSize,
        children: shimmeredChildren,
      );
    } else if (widget is Row) {
      return Row(
        key: widget.key,
        mainAxisAlignment: widget.mainAxisAlignment,
        crossAxisAlignment: widget.crossAxisAlignment,
        mainAxisSize: widget.mainAxisSize,
        children: shimmeredChildren,
      );
    } else if (widget is Stack) {
      return Stack(
        key: widget.key,
        alignment: widget.alignment,
        textDirection: widget.textDirection,
        fit: widget.fit,
        clipBehavior: widget.clipBehavior,
        children: shimmeredChildren,
      );
    } else if (widget is ListView) {
      final listView = widget as ListView;
      return ListView(
        key: listView.key,
        scrollDirection: listView.scrollDirection,
        reverse: listView.reverse,
        controller: listView.controller,
        primary: listView.primary,
        physics: listView.physics,
        shrinkWrap: listView.shrinkWrap,
        padding: listView.padding,
        itemExtent: listView.itemExtent,
        prototypeItem: listView.prototypeItem,
        cacheExtent: listView.cacheExtent,
        semanticChildCount: listView.semanticChildCount,
        dragStartBehavior: listView.dragStartBehavior,
        keyboardDismissBehavior: listView.keyboardDismissBehavior,
        restorationId: listView.restorationId,
        clipBehavior: listView.clipBehavior,
        children: shimmeredChildren,
      );
    }
    // Add other MultiChildRenderObjectWidget types as needed

    // Fallback to the original widget
    return widget;
  }
}
