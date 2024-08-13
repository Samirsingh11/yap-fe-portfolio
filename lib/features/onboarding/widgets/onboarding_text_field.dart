import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:yap/theme/theme_extensions.dart';

class OnboardingTextField extends StatelessWidget {
  const OnboardingTextField({
    super.key,
    this.hintText,
    this.focusNode,
    this.onChanged,
    this.keyboardType,
    this.textInputAction,
    this.onFieldSubmitted,
    this.autofocus = false,
    this.inputFormatters = const [],
    this.textCapitalization = TextCapitalization.none,
    this.autofillHints,
    this.controller,
  });

  final String? hintText;
  final bool autofocus;
  final TextCapitalization textCapitalization;
  final FocusNode? focusNode;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final void Function(String)? onChanged;
  final void Function(String)? onFieldSubmitted;
  final List<TextInputFormatter> inputFormatters;
  final Iterable<String>? autofillHints;
  final TextEditingController? controller;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      autofocus: autofocus,
      inputFormatters: inputFormatters,
      textCapitalization: textCapitalization,
      onChanged: onChanged,
      keyboardType: keyboardType,
      minLines: 1,
      maxLines: 1,
      cursorHeight: 45.h,
      textInputAction: textInputAction,
      onFieldSubmitted: onFieldSubmitted,
      textAlign: TextAlign.center,
      textAlignVertical: TextAlignVertical.center,
      style: context.textTheme.displayLarge?.copyWith(
        color: context.tokens.contentPrimaryColor,
      ),
      autofillHints: autofillHints,
      decoration: InputDecoration(
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
        errorBorder: InputBorder.none,
        disabledBorder: InputBorder.none,
        focusedErrorBorder: InputBorder.none,
        hintText: hintText,
        hintStyle: context.textTheme.displayLarge?.copyWith(
          color: context.tokens.contentDisabledColor,
        ),
      ),
    );
  }
}
