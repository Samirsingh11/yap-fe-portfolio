import 'package:flutter/material.dart';
import 'package:yap/widgets/custom_loader.dart';

class LoadingOverlay extends StatelessWidget {
  const LoadingOverlay({
    super.key,
    this.showCircularLoader = true,
    this.renderModalBarrier = true,
    this.opacity = _defaultLoaderOpacity,
    required this.isLoading,
    required this.child,
  });

  final bool isLoading;
  final bool showCircularLoader;
  final bool renderModalBarrier;
  final Widget child;
  final double opacity;

  static const _defaultLoaderOpacity = 0.06;

  static Color getOverlayColor(
    BuildContext context, {
    double opacity = _defaultLoaderOpacity,
  }) =>
      Theme.of(context).colorScheme.primary.withOpacity(opacity);

  @override
  Widget build(BuildContext context) {
    // ignore: deprecated_member_use
    return WillPopScope(
      onWillPop: isLoading ? () async => false : null,
      child: Stack(
        alignment: Alignment.center,
        children: [
          child,
          if (isLoading) ...[
            if (renderModalBarrier)
              ModalBarrier(
                dismissible: false,
                color: getOverlayColor(context, opacity: opacity),
              ),
            if (showCircularLoader) const CustomLoader(),
          ],
        ],
      ),
    );
  }
}
