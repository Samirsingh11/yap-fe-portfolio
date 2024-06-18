import 'package:flutter/material.dart';

class AuthScreen extends StatelessWidget {
  static const id = 'AuthScreen';

  const AuthScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(toolbarHeight: 0),
      extendBodyBehindAppBar: true,
    );
  }
}
