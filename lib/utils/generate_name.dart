import 'package:flutter/services.dart';
import 'package:yap/utils/generics.dart';

class NameGenerator {
  static String formatEditUpdate(String firstName, String? lastName) {
    return lastName != null && lastName.isNotEmpty
        ? '$firstName $lastName'
        : firstName;
  }
}

class InitialsGenerator {
  static String generateInitials(String firstName, String? lastName) {
    String firstInitial =
        firstName.isNotEmpty ? firstName[0].toUpperCase() : '';
    String lastInitial = lastName != null && lastName.isNotEmpty
        ? lastName[0].toUpperCase()
        : '';

    return '$firstInitial$lastInitial';
  }
}
