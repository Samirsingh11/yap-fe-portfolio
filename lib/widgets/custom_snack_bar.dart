import 'package:flutter/material.dart';
import 'package:yap/theme/theme_extensions.dart';
import 'package:yap/utils/generics.dart';
import 'package:yap/utils/globals.dart';

enum SnackBarType {
  success,
  error,
}

const kDefaultSnackBarDuration = Duration(seconds: 2);

void showSuccessSnackBar(
  String? text, {
  Duration duration = kDefaultSnackBarDuration,
  DismissDirection dismissDirection = DismissDirection.down,
  bool? showCloseIcon,
}) {
  _showSnackBar(
    text,
    duration: duration,
    snackBarType: SnackBarType.success,
    dismissDirection: dismissDirection,
    showCloseIcon: showCloseIcon,
  );
}

void showErrorSnackBar(
  String? text, {
  Duration duration = kDefaultSnackBarDuration,
  DismissDirection dismissDirection = DismissDirection.down,
  bool? showCloseIcon,
}) {
  _showSnackBar(
    text,
    duration: duration,
    snackBarType: SnackBarType.error,
    dismissDirection: dismissDirection,
    showCloseIcon: showCloseIcon,
  );
}

void _showSnackBar(
  String? text, {
  required SnackBarType snackBarType,
  Duration duration = kDefaultSnackBarDuration,
  required DismissDirection dismissDirection,
  bool? showCloseIcon,
}) {
  if (isNullOrBlank(text) || !Globals.isAppInForeground) return;

  final style = Globals.context.snackBarStyle;

  Color textColor;
  Color borderColor;
  Color backgroundColor;

  switch (snackBarType) {
    case SnackBarType.success:
      textColor = style.successTextColor;
      borderColor = style.successBorderColor;
      backgroundColor = style.errorBackgroundColor;
      break;
    case SnackBarType.error:
      textColor = style.errorTextColor;
      borderColor = style.errorBorderColor;
      backgroundColor = style.errorBackgroundColor;
      break;
  }

  try {
    Globals.scaffoldMessengerKey.currentState
      ?..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(
            text!,
            style: Globals.context.textTheme.paragraphMedium?.copyWith(
              color: textColor,
            ),
          ),
          dismissDirection: dismissDirection,
          shape: RoundedRectangleBorder(
            side: BorderSide(color: borderColor),
            borderRadius: BorderRadius.circular(15),
          ),
          backgroundColor: backgroundColor,
          clipBehavior: Clip.none,
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
          margin: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 5,
          ),
          duration: duration,
          showCloseIcon: showCloseIcon,
          closeIconColor: textColor,
        ),
      );
  } catch (_) {}
}
