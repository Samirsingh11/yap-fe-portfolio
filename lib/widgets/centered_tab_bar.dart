import 'package:flutter/material.dart';
import 'package:yap/theme/theme_extensions.dart';

class CenteredTabBarChild {
  final String title;
  final bool builderCoversFullScreen;
  final Widget Function(BuildContext) builder;
  final Color? backgroundColor;
  final Color? titleSelectedColor;
  final Color? titleUnselectedColor;

  const CenteredTabBarChild({
    required this.title,
    required this.builder,
    this.builderCoversFullScreen = false,
    this.backgroundColor,
    this.titleSelectedColor,
    this.titleUnselectedColor,
  });
}

class CenteredTabBar extends StatefulWidget {
  const CenteredTabBar({
    super.key,
    this.defaultSelectedIndex,
    required this.children,
    this.onSwitch,
  });

  final int? defaultSelectedIndex;
  final List<CenteredTabBarChild> children;
  final void Function(int)? onSwitch;

  static double getTopPadding(BuildContext context) =>
      MediaQuery.paddingOf(context).top + 46;

  @override
  State<CenteredTabBar> createState() => _CenteredTabBarState();
}

class _CenteredTabBarState extends State<CenteredTabBar> {
  static const _switchDuration = Duration(milliseconds: 350);
  static const _curve = Curves.easeInOutCubic;

  late final PageController _pageController;

  late int _selectedIdx;

  final _isAnimatingNotifier = ValueNotifier(false);

  Color? _selectedTitleColor;
  Color? _unselectedTitleColor;

  void _updateTitleColors() {
    _selectedTitleColor = widget.children[_selectedIdx].titleSelectedColor;
    _unselectedTitleColor = widget.children[_selectedIdx].titleUnselectedColor;
  }

  @override
  void initState() {
    super.initState();

    _selectedIdx = widget.defaultSelectedIndex ?? (widget.children.length ~/ 2);

    _updateTitleColors();
    _pageController = PageController(initialPage: _selectedIdx);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final titleWidth = screenWidth / 3;

    final tabWidgets = <Widget>[];

    final padding = MediaQuery.paddingOf(context);

    for (int i = 0; i < widget.children.length; i++) {
      final isSelected = _selectedIdx == i;
      final pos = i - _selectedIdx;

      final currChild = widget.children[i];

      tabWidgets.add(
        AnimatedPositioned(
          curve: _curve,
          top: padding.top,
          left: (pos + 1) * titleWidth,
          width: titleWidth,
          duration: _switchDuration,
          child: ValueListenableBuilder(
            valueListenable: _isAnimatingNotifier,
            builder: (context, isAnimating, _) {
              return InkWell(
                splashColor: Colors.transparent,
                highlightColor: Colors.transparent,
                hoverColor: Colors.transparent,
                onTap: isAnimating
                    ? null
                    : () {
                        _isAnimatingNotifier.value = true;

                        _selectedIdx = i;
                        setState(() {});

                        _pageController.animateToPage(
                          i,
                          duration: _switchDuration,
                          curve: _curve,
                        );

                        Future.delayed(
                          Duration(
                            microseconds: _switchDuration.inMicroseconds ~/ 2,
                          ),
                          () {
                            _updateTitleColors();
                            setState(() {});

                            widget.onSwitch?.call(i);
                          },
                        );

                        Future.delayed(
                          _switchDuration,
                          () => _isAnimatingNotifier.value = false,
                        );
                      },
                child: AnimatedAlign(
                  duration: _switchDuration,
                  curve: _curve,
                  alignment: isSelected
                      ? Alignment.center
                      : (pos < 0
                          ? Alignment.centerLeft
                          : Alignment.centerRight),
                  child: AnimatedPadding(
                    duration: _switchDuration,
                    curve: _curve,
                    padding: (isSelected
                            ? EdgeInsets.zero
                            : (pos < 0
                                ? const EdgeInsets.only(left: 20)
                                : const EdgeInsets.only(right: 20)))
                        .copyWith(top: 12, bottom: 12),
                    child: Text(
                      currChild.title,
                      style: Theme.of(context)
                          .textTheme
                          .headlineSmall
                          ?.copyWith(
                            color: isSelected
                                ? _selectedTitleColor ??
                                    Theme.of(context).tokens.contentPrimaryColor
                                : _unselectedTitleColor ??
                                    Theme.of(context)
                                        .tokens
                                        .contentPrimaryColor
                                        .withOpacity(0.5),
                          ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      );
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        PageView.builder(
          physics: const NeverScrollableScrollPhysics(),
          controller: _pageController,
          itemCount: widget.children.length,
          itemBuilder: (context, index) =>
              widget.children[index].builderCoversFullScreen
                  ? widget.children[index].builder(context)
                  : Material(
                      color: widget.children[index].backgroundColor,
                      child: Padding(
                        padding: EdgeInsets.only(
                          top: CenteredTabBar.getTopPadding(context),
                        ),
                        child: widget.children[index].builder(context),
                      ),
                    ),
        ),
        ...tabWidgets,
      ],
    );
  }
}
