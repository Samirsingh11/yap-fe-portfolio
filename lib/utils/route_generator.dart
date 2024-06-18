import 'package:flutter/material.dart';
import 'package:yap/features/splash/view/splash_screen.dart';

class _CustomRouteBuilder extends MaterialPageRoute {
  final Duration? transitionDurationOverride;

  _CustomRouteBuilder({
    required super.builder,
    super.settings,
    this.transitionDurationOverride,
  });

  @override
  Curve get barrierCurve => Curves.easeInOutCubic;

  @override
  Duration get transitionDuration =>
      transitionDurationOverride ?? const Duration(milliseconds: 500);
}

class RouteGenerator {
  static const initialRoute = SplashScreen.id;

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    MaterialPageRoute routeBuilder({
      required Widget Function(BuildContext) builder,
      Duration? transitionDurationOverride,
    }) =>
        _CustomRouteBuilder(
          builder: builder,
          settings: settings,
          transitionDurationOverride: transitionDurationOverride,
        );

    // final args = settings.arguments as dynamic;

    switch (settings.name) {
      case SplashScreen.id:
        return routeBuilder(
          builder: (_) => const SplashScreen(),
        );
      default:
        return routeBuilder(
          builder: (context) => Scaffold(
            body: Center(
              child: Text(
                'ROUTE\n\n${settings.name}\n\nNOT FOUND',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
            ),
          ),
        );
    }
  }
}
