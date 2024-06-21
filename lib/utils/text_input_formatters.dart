import 'package:flutter/services.dart';
import 'package:yap/utils/generics.dart';

class NameInputTextFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (isNullOrBlank(oldValue.text) && newValue.text.endsWith(' ')) {
      return oldValue;
    }

    if (newValue.text.contains('  ')) return oldValue;

    final isValid = checkStringContainsAlphanumerics(
      newValue.text,
      allowedCharacters: [' '],
    );

    if (!isValid) return oldValue;

    return newValue;
  }
}
