import 'package:flutter/material.dart';

class BottomSheetHandleBar extends StatelessWidget {
  const BottomSheetHandleBar({
    super.key,
    required this.color,
  });

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 36,
        height: 4,
        margin: const EdgeInsets.only(top: 12, bottom: 8),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(120),
        ),
      ),
    );
  }
}
