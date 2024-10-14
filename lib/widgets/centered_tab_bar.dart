import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:screenshot/screenshot.dart';
import 'package:yap/features/home/add/view/add_friend_screen.dart';
import 'package:yap/features/home/inbox/bloc/red_dot_inbox_bloc.dart';
import 'package:yap/features/home/questions/bloc/questions_bloc.dart';
import 'package:yap/theme/theme_extensions.dart';
import 'package:yap/utils/bloc_cache.dart';
import 'package:yap/utils/constants.dart';
import 'package:yap/utils/globals.dart';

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

typedef CenteredTabBarGetter = GlobalKey<_CenteredTabBarState>;

class CenteredTabBar extends StatefulWidget {
  static final GlobalKey<_CenteredTabBarState> globalKey =
      GlobalKey<_CenteredTabBarState>();

  CenteredTabBar({
    Key? key,
    this.defaultSelectedIndex,
    required this.children,
    this.onSwitch,
  }) : super(key: globalKey);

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

  @override
  void setState(VoidCallback fn) {
    if (!mounted) return;

    final multipleSwitchCheck = ((Globals.multipleSwitchesTimeCheck != null
                ? DateTime.now().difference(Globals.multipleSwitchesTimeCheck!)
                : null) ??
            Duration(
                milliseconds: Constants
                    .MultipleSwitchAnimationSetStateDebouncerFallBackMilis)) <
        Duration(
            milliseconds:
                Constants.MultipleSwitchAnimationSetStateDebouncerMilis);

    if (multipleSwitchCheck) {
      final now = DateTime.now();
      final animationStartTime = Globals.switchPageAnimationStart;
      final timeSinceAnimationStart = animationStartTime != null
          ? now.difference(animationStartTime)
          : Duration(
              milliseconds: Constants
                  .SingleSwitchAnimationSetStateDebouncerFallBackMilis);

      if (timeSinceAnimationStart >
          Duration(
              milliseconds:
                  Constants.SingleSwitchAnimationSetStateDebouncerMilis)) {
        super.setState(fn);
      } else {
        Future.delayed(
            Duration(
                milliseconds: Constants
                    .SingleSwitchAnimationSetStateDebouncerFinalWaitMilis), () {
          if (mounted) setState(fn);
        });
      }
    } else {
      if (!multipleSwitchCheck) {
        super.setState(fn);
      }
    }
  }

  late int selectedIdx;
  late PageController _pageController;
  late ValueNotifier<double> _pageNotifier;

  final List<Widget?> _screenCache = [];
  late List<bool> _screenBuilt;

  Color? _selectedTitleColor;
  Color? _unselectedTitleColor;

  @override
  void initState() {
    super.initState();
    selectedIdx = widget.defaultSelectedIndex ?? (widget.children.length ~/ 2);

    _screenCache.length = widget.children.length;
    _screenBuilt = List<bool>.filled(widget.children.length, false);

    _pageController = PageController(initialPage: selectedIdx);
    _pageNotifier = ValueNotifier(selectedIdx.toDouble());
    _pageController.addListener(_handlePageChange);
  }

  void _handlePageChange() {
    Globals.switchPageAnimationStart = DateTime.now();
    _pageNotifier.value = _pageController.page ?? selectedIdx.toDouble();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _updateTitleColors();
    _buildScreen(selectedIdx);
  }

  void _updateTitleColors() {
    _selectedTitleColor = widget.children[selectedIdx].titleSelectedColor;
    _unselectedTitleColor = widget.children[selectedIdx].titleUnselectedColor;
  }

  @override
  void dispose() {
    _pageController.removeListener(_handlePageChange);
    _pageController.dispose();
    _pageNotifier.dispose();
    super.dispose();
  }

  void goToPage(int index, {Duration? duration}) {
    if ((selectedIdx - index).abs() > 1) {
      Globals.multipleSwitchesTimeCheck = DateTime.now();
    }
    _onTabTapped(index, duration: duration);
  }

  void _onTabTapped(int index, {Duration? duration}) {
    if (selectedIdx == index) return;
    _pageController.animateToPage(index,
        duration: duration ?? _switchDuration, curve: _curve);
  }

  void _onPageChanged(int index) {
    AddFriendScreen.globalKey.currentState
        ?.toRefreshAddFriendScreenPage(force: true);
    setState(() {
      selectedIdx = index;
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
    }
    return _screenCache[index]!;
  }

  void handleChildDragUpdate(double dragPercentage) {
    final currentPage = _pageController.page ?? 0;
    final nextPage = _pageController.page! + dragPercentage;

    if ((currentPage == 0 && dragPercentage < 0) ||
        (currentPage == widget.children.length - 1 && dragPercentage > 0)) {
      _pageController.jumpTo(_pageController.position.pixels +
          (dragPercentage * _pageController.position.viewportDimension));
    }
  }

  @override
  Widget build(BuildContext context) {
    _updateTitleColors();
    final screenWidth = MediaQuery.sizeOf(context).width;
    final titleWidth = screenWidth / 3;
    final padding = MediaQuery.paddingOf(context);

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
        ValueListenableBuilder<double>(
          valueListenable: _pageNotifier,
          builder: (context, page, _) {
            return Stack(
              children: List.generate(widget.children.length, (i) {
                final currChild = widget.children[i];
                final swipeOffset = (i - page);

                final smoothPosition = titleWidth + (swipeOffset * titleWidth);

                final questionBlocState =
                    BlocCache.getBloc<QuestionsBloc>().state;

                bool showQuestionColor = false;
                Color? questionUnselectedColor;
                if (i == 2 && selectedIdx != i && Constants.questionColorShow) {
                  final questionAt = (questionBlocState is QuestionsLoaded)
                      ? questionBlocState.questions
                          ?.elementAtOrNull(Globals.currQuestionIndex ?? 0)
                      : null;
                  questionUnselectedColor =
                      (questionAt?.colorTitle ?? questionAt?.color) ??
                          _unselectedTitleColor;

                  showQuestionColor = true;
                } else {
                  questionUnselectedColor = null;
                }

                return Positioned(
                  top: padding.top,
                  left: smoothPosition,
                  width: titleWidth,
                  child: GestureDetector(
                    onTap: () => _onTabTapped(i),
                    child: Align(
                      alignment: Alignment.center,
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 12.h),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Opacity(
                              opacity: 0.5 +
                                  (0.5 *
                                      (showQuestionColor
                                          ? 1
                                          : (1 -
                                              swipeOffset
                                                  .abs()
                                                  .clamp(0.0, 1.0)))),
                              child: Text(
                                currChild.title,
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineSmall
                                    ?.copyWith(
                                      color: Color.lerp(
                                        (questionUnselectedColor ??
                                                _unselectedTitleColor) ??
                                            Theme.of(context)
                                                .tokens
                                                .contentPrimaryColor
                                                .withOpacity(0.5),
                                        _selectedTitleColor ??
                                            Theme.of(context)
                                                .tokens
                                                .contentPrimaryColor,
                                        (1 - swipeOffset.abs()).clamp(0.0, 1.0),
                                      ),
                                    ),
                              ),
                            ),
                            if (currChild.title == 'inbox' ||
                                currChild.title == 'add+') ...[
                              const SizedBox(width: 4),
                              BlocBuilder<RedDotInboxBloc, RedDotInboxState>(
                                builder: (context, state) {
                                  if (state is RedDotInboxStateLoaded) {}
                                  if (state is RedDotInboxStateLoaded &&
                                      (currChild.title == 'inbox'
                                          ? state.data.hasData
                                          : state.data.addFriendScreenRedDot ==
                                              true)) {
                                    return Padding(
                                      padding: EdgeInsets.only(top: 5.h),
                                      child: CircleAvatar(
                                        radius: 3.r,
                                        backgroundColor:
                                            context.tokens.unreadInboxColor,
                                      ),
                                    );
                                  }
                                  return const SizedBox.shrink();
                                },
                              )
                            ]
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }),
            );
          },
        ),
      ],
    );
  }
}
