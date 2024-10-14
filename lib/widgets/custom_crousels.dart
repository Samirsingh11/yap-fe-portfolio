import 'dart:async';
import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CustomCarouselController extends ChangeNotifier {
  _CustomCarouselState? _state;
  int get currentIndex => _state?._currentPage ?? 0;

  void nextPage() {
    _state?.nextPage();
    notifyListeners();
  }

  void jumpToPage(int page) {
    _state?.jumpToPage(page);
    notifyListeners();
  }

  void _updatePage(int page) {
    _state?._currentPage = page;
    notifyListeners();
  }
}

class CustomCarousel extends StatefulWidget {
  final List<Widget> items;
  final double height;
  final Duration autoPlayInterval;
  final Duration animationDuration;
  final Curve animationCurve;
  final bool enableAutoPlay;
  final bool enlargeCenterPage;
  final double viewportFraction;
  final Widget Function(BuildContext, int, int, double)? indicatorBuilder;
  final IndicatorPosition indicatorPosition;
  final EdgeInsetsGeometry indicatorMargin;
  final CustomCarouselController? controller;

  CustomCarousel({
    Key? key,
    required this.items,
    this.height = 200,
    this.autoPlayInterval = const Duration(seconds: 4),
    this.animationDuration = const Duration(milliseconds: 800),
    this.animationCurve = Curves.fastOutSlowIn,
    this.enableAutoPlay = false,
    this.enlargeCenterPage = false,
    this.viewportFraction = 1.0,
    this.indicatorBuilder,
    this.indicatorPosition = IndicatorPosition.bottom,
    this.indicatorMargin = const EdgeInsets.only(top: 20),
    this.controller,
  }) : super(key: key);

  @override
  _CustomCarouselState createState() => _CustomCarouselState();
}

class _CustomCarouselState extends State<CustomCarousel> {
  late PageController _pageController;
  int _currentPage = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(
      viewportFraction: widget.viewportFraction,
      initialPage: _currentPage,
    );

    widget.controller?._state = this;

    if (widget.enableAutoPlay) {
      _startAutoPlay();
    }
  }

  void _startAutoPlay() {
    _timer = Timer.periodic(widget.autoPlayInterval, (Timer timer) {
      nextPage();
    });
  }

  void nextPage() {
    final nextPage =
        _currentPage < widget.items.length - 1 ? _currentPage + 1 : 0;
    _pageController.animateToPage(
      nextPage,
      duration: widget.animationDuration,
      curve: widget.animationCurve,
    );
  }

  void jumpToPage(int page) {
    _pageController.jumpToPage(page);
  }

  @override
  void dispose() {
    _pageController.dispose();
    _timer?.cancel();
    super.dispose();
  }

  Widget _buildCarousel() {
    return SizedBox(
      height: widget.height,
      child: PageView.builder(
        controller: _pageController,
        itemCount: widget.items.length,
        itemBuilder: (context, index) {
          if (widget.enlargeCenterPage) {
            return Transform.scale(
              scale: index == _currentPage ? 1.0 : 0.9,
              child: widget.items[index],
            );
          }
          return widget.items[index];
        },
        onPageChanged: (index) {
          setState(() {
            _currentPage = index;
          });
          widget.controller?._updatePage(index);
        },
      ),
    );
  }

  Widget _buildIndicator() {
    if (widget.indicatorBuilder == null) return SizedBox.shrink();
    return Container(
      margin: widget.indicatorMargin,
      child: AnimatedBuilder(
        animation: _pageController,
        builder: (context, child) {
          return widget.indicatorBuilder!(
            context,
            _currentPage,
            widget.items.length,
            _pageController.hasClients
                ? _pageController.page ?? _currentPage.toDouble()
                : _currentPage.toDouble(),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> children = [_buildCarousel(), _buildIndicator()];

    switch (widget.indicatorPosition) {
      case IndicatorPosition.top:
        return Column(children: children.reversed.toList());
      case IndicatorPosition.bottom:
        return Column(children: children);
      case IndicatorPosition.left:
        return Row(children: children.reversed.toList());
      case IndicatorPosition.right:
        return Row(children: children);
    }
  }
}

enum IndicatorPosition { top, bottom, left, right }
