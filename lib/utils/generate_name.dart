import 'package:flutter/services.dart';
import 'package:yap/utils/generics.dart';

class NameGenerator {
  static String formatEditUpdate(String firstName, String? lastName) {
    return lastName != null && lastName.isNotEmpty
        ? '$firstName $lastName'
        : firstName;
  }
}
