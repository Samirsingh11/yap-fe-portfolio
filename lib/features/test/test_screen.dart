import 'dart:io';
import 'dart:math';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_carousel_widget/flutter_carousel_widget.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:yap/theme/theme_extensions.dart';
import 'package:yap/utils/custom_buttom_sheet.dart';
import 'package:yap/widgets/custom_crousels.dart';
import 'package:yap/widgets/custom_invite_card.dart';
import 'package:yap/widgets/custom_popup_widget.dart';
import 'package:yap/widgets/image_handler.dart';

class TestScreen extends StatelessWidget {
  static const id = 'TestScreen';
  const TestScreen({
    super.key,
  });

  @override
  Widget build(
    BuildContext context,
  ) {
    return ElevatedButton(
        onPressed: () {
          bottomSheet(context);
        },
        child: const Text('test'));
  }
}

class NumberedCircleIndicator extends StatelessWidget {
  final int currentIndex;
  final int itemCount;
  final double pageDelta;
  final double itemSpacing;
  final double indicatorRadius;
  final Color activeColor;
  final Color inactiveColor;
  final TextStyle textStyle;
  final TextStyle inactiveTextStyle;

  const NumberedCircleIndicator(
      {Key? key,
      required this.currentIndex,
      required this.itemCount,
      required this.pageDelta,
      this.itemSpacing = 16,
      this.indicatorRadius = 16,
      this.activeColor = Colors.black,
      this.inactiveColor = const Color(0xffF7F7F7),
      this.textStyle = const TextStyle(
          color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600),
      this.inactiveTextStyle = const TextStyle(
          color: Color(0xff171717), fontSize: 14, fontWeight: FontWeight.w600)})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(
        itemCount,
        (index) {
          final distance = (pageDelta - index).abs();
          const double scale = 1;
          final color = Color.lerp(
              inactiveColor, activeColor, 1 - distance.clamp(0.0, 1.0))!;

          final finalTextStyle = TextStyle.lerp(
              inactiveTextStyle, textStyle, 1 - distance.clamp(0.0, 1.0));

          return Transform.scale(
            scale: scale,
            child: Row(
              children: [
                Container(
                  width: indicatorRadius * 2,
                  height: indicatorRadius * 2,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: color,
                  ),
                  child: Center(
                    child: Text(
                      '${index + 1}',
                      style: finalTextStyle,
                    ),
                  ),
                ),
                if (itemCount - 1 != index) ...[
                  CustomImageHandler(
                    fontSizeFor: 31,
                    imagePath: 'assets/images/numeric_seperator.png',
                    width: 28.21.w,
                    height: 1.h,
                  ),
                ]
              ],
            ),
          );
        },
      ),
    );
  }
}

void bottomSheet(BuildContext context) {
  final List<String> items = ['Slide 1', 'Slide 2', 'Slide 3', 'Slide 4'];
  CustomBottomSheet.show(
      context: context,
      builder: (builder) {
        return CustomCarousel(
          items: [
            Container(color: Colors.red, child: Center(child: Text('Slide 1'))),
            Container(
                color: Colors.blue, child: Center(child: Text('Slide 2'))),
            Container(
                color: Colors.green, child: Center(child: Text('Slide 3'))),
          ],
          height: 200,
          enableAutoPlay: false,
          enlargeCenterPage: true,
          viewportFraction: 0.8,
          indicatorBuilder: (context, currentIndex, itemCount, pageDelta) {
            return NumberedCircleIndicator(
              currentIndex: currentIndex,
              itemCount: itemCount,
              pageDelta: pageDelta,
            );
          },
        );
      });
}
