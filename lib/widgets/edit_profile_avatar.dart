import 'package:flutter/material.dart';

class CustomEditProfileAvatar extends StatelessWidget {
  final double iconSize;
  final CircleAvatar circularAvatar;

  CustomEditProfileAvatar({
    required this.circularAvatar,
    required this.iconSize,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        circularAvatar,
        Positioned(
          bottom: 80,
          right: -5,
          child: Container(
            padding: EdgeInsets.all(iconSize / 3),
            decoration: const ShapeDecoration(
              color: Colors.white,
              shape: OvalBorder(
                side: BorderSide(
                  width: 1,
                  strokeAlign: BorderSide.strokeAlignOutside,
                  color: Color(0xFFF7F7F7),
                ),
              ),
            ),
            child: Icon(
              Icons.edit,
              size: iconSize,
              color: Colors.grey,
            ),
          ),
        ),
      ],
    );
  }
}
