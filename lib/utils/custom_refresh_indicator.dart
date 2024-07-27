import 'package:flutter/material.dart';

class CustomRefreshIndicator extends StatefulWidget {
  final Widget child;
  final Future<void> Function() onRefresh;
  final Widget customLoader;

  const CustomRefreshIndicator({
    required this.child,
    required this.onRefresh,
    required this.customLoader,
    Key? key,
  }) : super(key: key);

  @override
  _CustomRefreshIndicatorState createState() => _CustomRefreshIndicatorState();
}

class _CustomRefreshIndicatorState extends State<CustomRefreshIndicator> {
  final ScrollController _scrollController = ScrollController();
  bool _isRefreshing = false;
  double _pullDistance = 0.0;

  Future<void> _refresh() async {
    setState(() {
      _isRefreshing = true;
    });

    await widget.onRefresh();

    setState(() {
      _isRefreshing = false;
      _pullDistance = 0.0; // Reset pull distance after refresh
    });
  }

  @override
  Widget build(BuildContext context) {
    return NotificationListener<ScrollNotification>(
      onNotification: (scrollNotification) {
        if (scrollNotification is ScrollStartNotification) {
          _pullDistance = 0.0;
        }

        if (scrollNotification is ScrollUpdateNotification) {
          // Only consider pulling down when at the top
          if (_scrollController.position.pixels <= 0) {
            _pullDistance -= scrollNotification.scrollDelta ?? 0;
            if (_pullDistance < -100 && !_isRefreshing) {
              _refresh();
            }
          }
        }

        // Allow overscroll behavior
        if (scrollNotification is OverscrollNotification) {
          if (_scrollController.position.pixels <= 0) {
            _pullDistance -= scrollNotification.overscroll;
            if (_pullDistance < -100 && !_isRefreshing) {
              _refresh();
            }
          }
        }

        return false; // Don't stop the notification from propagating
      },
      child: Stack(
        children: [
          SingleChildScrollView(
            controller: _scrollController,
            physics: AlwaysScrollableScrollPhysics(),
            child: widget.child,
          ),
          if (_isRefreshing)
            Positioned(
              top: 16.0,
              left: 0,
              right: 0,
              child: Center(
                child: widget.customLoader,
              ),
            ),
        ],
      ),
    );
  }
}
