import 'dart:ui';

import 'package:flutter/material.dart';

class NoAnimationModalRoute<T> extends ModalRoute<T> {
  final WidgetBuilder builder;

  NoAnimationModalRoute({required this.builder});

  @override
  Duration get transitionDuration => Duration.zero;

  @override
  bool get barrierDismissible => true;

  @override
  Color get barrierColor => Colors.black.withOpacity(0.6);

  @override
  String get barrierLabel => 'Dismiss';

  @override
  bool get maintainState => true; // Implement this getter

  @override
  bool get opaque => false; // Implement this getter

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) {
    return builder(context);
  }

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return child;
  }
}

void customPopupWidget(BuildContext context, {required WidgetBuilder builder}) {
  Navigator.of(context).push(
    NoAnimationModalRoute(
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: Stack(
            children: [
              Positioned(
                top: 0,
                bottom: 0,
                left: 0,
                right: 0,
                child: GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  child: BackdropFilter(
                    filter: ImageFilter.compose(
                      outer: ImageFilter.blur(sigmaX: 6.0, sigmaY: 6.0),
                      inner: ColorFilter.mode(
                        Colors.black.withOpacity(0.6),
                        BlendMode.srcATop,
                      ),
                    ),
                    child: Container(
                      color: Colors.transparent,
                    ),
                  ),
                ),
              ),
              Align(
                alignment: Alignment.center,
                child: Container(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.of(context).size.height * 0.9,
                    maxWidth: MediaQuery.of(context).size.width,
                  ),
                  child: builder(context),
                ),
              ),
            ],
          ),
        );
      },
    ),
  );
}
