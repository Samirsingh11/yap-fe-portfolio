import 'package:flutter/material.dart';

class CustomLoader extends StatelessWidget {
  final bool visible;

  const CustomLoader({super.key, this.visible = true});

  @override
  Widget build(BuildContext context) {
    return visible
        ? const Center(
            child: CircularProgressIndicator(),
          )
        : const SizedBox.shrink();
  }
}
