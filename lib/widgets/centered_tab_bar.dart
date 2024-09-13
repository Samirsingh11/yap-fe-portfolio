import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:yap/features/home/add/view/add_friend_screen.dart';
import 'package:yap/features/home/inbox/bloc/red_dot_inbox_bloc.dart';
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
      MediaQuery.paddingOf(context).top + 46.h;

  @override
  State<CenteredTabBar> createState() => _CenteredTabBarState();
}

class _CenteredTabBarState extends State<CenteredTabBar>
    with SingleTickerProviderStateMixin {
  static const _switchDuration = Duration(milliseconds: 350);
  static const _curve = Curves.easeInOutCubic;

  late int _selectedIdx;
  late int _previousIdx;

  late final AnimationController _animationController;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _fadeAnimation;

  final List<Widget?> _screenCache = [];
  late List<bool> _screenBuilt;
  late PageController _pageController;

  Color? _selectedTitleColor;
  Color? _unselectedTitleColor;

  @override
  void initState() {
    super.initState();
    _selectedIdx = widget.defaultSelectedIndex ?? (widget.children.length ~/ 2);
    _previousIdx = _selectedIdx;

    _screenCache.length = widget.children.length;
    _screenBuilt = List<bool>.filled(widget.children.length, false);

    _animationController = AnimationController(
      vsync: this,
      duration: _switchDuration,
    );

    _slideAnimation = Tween<Offset>(
      begin: Offset.zero,
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: _curve,
    ));

    _fadeAnimation = Tween<double>(
      begin: 1.0,
      end: 0.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: _curve,
    ));

    _pageController = PageController(initialPage: _selectedIdx);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _updateTitleColors();
    _buildScreen(_selectedIdx);
  }

  void _updateTitleColors() {
    _selectedTitleColor = widget.children[_selectedIdx].titleSelectedColor;
    _unselectedTitleColor = widget.children[_selectedIdx].titleUnselectedColor;
  }

  @override
  void dispose() {
    _animationController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  void _onTabTapped(int index) {
    if (_selectedIdx == index) return;

    setState(() {
      _previousIdx = _selectedIdx;
      _selectedIdx = index;
      _updateTitleColors();

      if (!_screenBuilt[index]) {
        _buildScreen(index);
      }

      final direction = _selectedIdx > _previousIdx ? 1.0 : -1.0;
      _slideAnimation = Tween<Offset>(
        begin: Offset(direction, 0.0),
        end: Offset.zero,
      ).animate(CurvedAnimation(
        parent: _animationController,
        curve: _curve,
      ));

      _fadeAnimation = Tween<double>(
        begin: 0.0,
        end: 1.0,
      ).animate(CurvedAnimation(
        parent: _animationController,
        curve: _curve,
      ));

      _animationController.forward(from: 0.0);
    });

    _pageController.animateToPage(index,
        duration: _switchDuration, curve: _curve);

    widget.onSwitch?.call(index);
  }

  void _onPageChanged(int index) {
    AddFriendScreen.globalKey.currentState
        ?.toRefreshAddFriendScreenPage(force: true);
    setState(() {
      _previousIdx = _selectedIdx;
      _selectedIdx = index;
      _updateTitleColors();

      if (!_screenBuilt[index]) {
        _buildScreen(index);
      }
    });
    widget.onSwitch?.call(index);
  }

  Widget _buildScreen(int index) {
    if (!_screenBuilt[index]) {
      _screenCache[index] = widget.children[index].builderCoversFullScreen
          ? widget.children[index].builder(context)
          : Material(
              color: widget.children[index].backgroundColor,
              child: Padding(
                padding: EdgeInsets.only(
                  top: CenteredTabBar.getTopPadding(context),
                ),
                child: widget.children[index].builder(context),
              ),
            );
      _screenBuilt[index] = true;
    } else {
      // print("Using cached screen for index $index");
    }
    return _screenCache[index]!;
  }

  @override
  Widget build(BuildContext context) {
    _updateTitleColors();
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
          child: InkWell(
            splashColor: Colors.transparent,
            highlightColor: Colors.transparent,
            hoverColor: Colors.transparent,
            onTap: () => _onTabTapped(i),
            child: AnimatedAlign(
              duration: _switchDuration,
              curve: _curve,
              alignment: isSelected
                  ? Alignment.center
                  : (pos < 0 ? Alignment.centerLeft : Alignment.centerRight),
              child: AnimatedPadding(
                duration: _switchDuration,
                curve: _curve,
                padding: (isSelected
                        ? EdgeInsets.zero
                        : (pos < 0
                            ? EdgeInsets.only(left: 20.w)
                            : EdgeInsets.only(right: 20.w)))
                    .copyWith(top: 12.h, bottom: 12.h),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(currChild.title,
                        style:
                            Theme.of(context).textTheme.headlineSmall?.copyWith(
                                  color: isSelected
                                      ? _selectedTitleColor ??
                                          Theme.of(context)
                                              .tokens
                                              .contentPrimaryColor
                                      : _unselectedTitleColor ??
                                          Theme.of(context)
                                              .tokens
                                              .contentPrimaryColor
                                              .withOpacity(0.5),
                                )),
                    if (currChild.title == 'inbox' ||
                        currChild.title == 'add+') ...[
                      const SizedBox(
                        width: 4,
                      ),
                      BlocBuilder<RedDotInboxBloc, RedDotInboxState>(
                          builder: (context, state) {
                        if (state is RedDotInboxStateLoaded &&
                            (currChild.title == 'inbox'
                                ? state.data.hasData
                                : state.data.addFriendScreenRedDot == true)) {
                          return Padding(
                              padding: EdgeInsets.only(top: 5.h),
                              child: CircleAvatar(
                                radius: 3.r,
                                backgroundColor:
                                    context.tokens.unreadInboxColor,
                              ));
                        }
                        return SizedBox.shrink();
                      })
                    ]
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        PageView.builder(
          controller: _pageController,
          onPageChanged: _onPageChanged,
          itemCount: widget.children.length,
          itemBuilder: (context, index) {
            return _buildScreen(index);
          },
        ),
        ...tabWidgets,
      ],
    );
  }
}
