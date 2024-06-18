import 'package:flutter/material.dart';
import 'package:yap/theme/theme_extensions.dart';

class PickInstitutionScreen extends StatelessWidget {
  static const id = 'PickInstitutionScreen';

  const PickInstitutionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        children: [
          Text(
            'pick your school',
            textAlign: TextAlign.center,
            style: context.textTheme.headlineLarge?.copyWith(
              color: context.tokens.contentPrimaryColor,
            ),
          ),
          const SizedBox(height: 48),
        ],
      ),
    );
  }
}
