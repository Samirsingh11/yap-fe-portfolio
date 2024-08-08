import 'package:flutter/material.dart';

Color? parseColorFromHex(String? hexString) {
  if (hexString == null || hexString == 'null') {
    return null;
  }

  if (hexString.toLowerCase().startsWith('color(0x') &&
      hexString.toLowerCase().endsWith(')')) {
    return parseColorFromHex(
      hexString.substring(8, hexString.length - 1),
    );
  }

  try {
    final buffer = StringBuffer();
    if (hexString.length == 6 || hexString.length == 7) buffer.write('ff');
    buffer.write(hexString.replaceFirst('#', ''));
    return Color(int.parse(buffer.toString(), radix: 16));
  } catch (_) {
    return null;
  }
}
