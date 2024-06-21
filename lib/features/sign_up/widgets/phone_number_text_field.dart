import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:yap/theme/theme_extensions.dart';

class PhoneNumberTextField extends StatelessWidget {
  const PhoneNumberTextField({
    super.key,
    this.hintText,
    this.controller,
    this.focusNode,
    this.onChanged,
    this.keyboardType,
    this.textInputAction,
    this.onFieldSubmitted,
    this.autofocus = false,
    this.inputFormatters = const [],
    this.textCapitalization = TextCapitalization.none,
  });

  final String? hintText;
  final bool autofocus;
  final TextEditingController? controller;
  final TextCapitalization textCapitalization;
  final FocusNode? focusNode;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final void Function(String)? onChanged;
  final void Function(String)? onFieldSubmitted;
  final List<TextInputFormatter> inputFormatters;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      autofocus: autofocus,
      inputFormatters: inputFormatters,
      controller: controller,
      textCapitalization: textCapitalization,
      onChanged: onChanged,
      keyboardType: keyboardType,
      minLines: 1,
      maxLines: 1,
      cursorHeight: 58,
      textInputAction: textInputAction,
      onFieldSubmitted: onFieldSubmitted,
      textAlign: TextAlign.center,
      textAlignVertical: TextAlignVertical.center,
      style: context.textTheme.displayMedium?.copyWith(
        color: context.tokens.contentPrimaryColor,
      ),
      decoration: InputDecoration(
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
        errorBorder: InputBorder.none,
        disabledBorder: InputBorder.none,
        focusedErrorBorder: InputBorder.none,
        hintText: hintText,
        hintStyle: context.textTheme.displayMedium?.copyWith(
          color: context.tokens.contentDisabledColor,
        ),
      ),
    );
  }
}
