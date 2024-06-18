import 'package:flutter/material.dart';
import 'package:yap/theme/app_theme.dart';
import 'package:yap/utils/route_generator.dart';

void main() {
  runApp(const _MainApp());
}

class _MainApp extends StatelessWidget {
  const _MainApp();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      initialRoute: RouteGenerator.initialRoute,
      onGenerateRoute: RouteGenerator.onGenerateRoute,
      themeMode: ThemeMode.light,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
    );
  }
}
