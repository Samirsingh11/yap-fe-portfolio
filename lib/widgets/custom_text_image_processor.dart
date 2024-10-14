import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:yap/widgets/image_handler.dart';

class TextImageProcessor {
  static final RegExp _imgRegex = RegExp(
      r"<\s*(img_path|img_url)\s*=\s*'([^']*)'(?:\s*,\s*height\s*=\s*(\d+))?(?:\s*,\s*width\s*=\s*(\d+))?\s*>",
      caseSensitive: false);

  static Widget processShareText(String text,
      {TextStyle? style, double? defaultHeight, double? defaultWidth}) {
    List<Widget> result = [];
    String remainingText = text;

    while (remainingText.isNotEmpty) {
      Match? match = _imgRegex.firstMatch(remainingText);

      if (match == null) {
        if (remainingText.isNotEmpty) {
          result.add(Text(remainingText, style: style));
        }
        break;
      }

      if (match.start > 0) {
        result.add(Text(remainingText.substring(0, match.start), style: style));
      }

      String? imagePath = match.group(2);
      double height = match.group(3) != null
          ? double.tryParse(match.group(3)!) ?? 20.h
          : defaultHeight ?? 20.h;
      double width = match.group(4) != null
          ? double.tryParse(match.group(4)!) ?? 20.w
          : defaultWidth ?? 20.w;

      if (imagePath != null) {
        result.add(CustomImageHandler(
            fontSizeFor: 31,
            height: height * 1.h,
            width: width * 1.w,
            borderRadius: 0,
            shape: BoxShape.rectangle,
            imagePath: imagePath,
            imageUrl: imagePath));
      }

      remainingText = remainingText.substring(match.end);
    }

    return Row(mainAxisAlignment: MainAxisAlignment.center, children: result);
  }

  static List<Widget> processShareTexts(List<String> texts,
      {TextStyle? style, double? defaultHeight, double? defaultWidth}) {
    return texts
        .map((text) => processShareText(text,
            style: style,
            defaultHeight: defaultHeight,
            defaultWidth: defaultWidth))
        .toList();
  }
}
