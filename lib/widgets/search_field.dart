import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:yap/theme/theme_extensions.dart';

class SearchField extends StatelessWidget {
  const SearchField({
    super.key,
    this.hintText,
    this.controller,
    this.focusNode,
    this.onChanged,
    this.keyboardType,
    this.textInputAction,
    this.onFieldSubmitted,
    this.autofocus = false,
    this.onTap,
    this.fillColor,
    this.fontColor,
    this.inputFormatters = const [],
    this.textCapitalization = TextCapitalization.none,
  });

  final String? hintText;
  final bool autofocus;
  final TextEditingController? controller;
  final TextCapitalization textCapitalization;
  final FocusNode? focusNode;
  final Color? fillColor;
  final void Function()? onTap;
  final Color? fontColor;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final void Function(String)? onChanged;
  final void Function(String)? onFieldSubmitted;
  final List<TextInputFormatter> inputFormatters;

  @override
  Widget build(BuildContext context) {
    final border = OutlineInputBorder(
      borderSide: BorderSide.none,
      borderRadius: BorderRadius.circular(10.0.r),
    );

    return TextFormField(
      autofocus: autofocus,
      onTap: onTap,
      inputFormatters: inputFormatters,
      controller: controller,
      textCapitalization: textCapitalization,
      onChanged: onChanged,
      keyboardType: keyboardType,
      minLines: 1,
      maxLines: 1,
      cursorHeight: 20,
      textInputAction: textInputAction,
      onFieldSubmitted: onFieldSubmitted,
      cursorColor:
          fontColor != null ? context.tokens.contentTertiaryColor : null,
      textAlignVertical: TextAlignVertical.center,
      style: context.textTheme.labelLarge?.copyWith(
        color: fontColor ?? context.tokens.contentPrimaryColor,
      ),
      decoration: InputDecoration(
        border: border,
        enabledBorder: border,
        focusedBorder: border,
        errorBorder: border,
        disabledBorder: border,
        focusedErrorBorder: InputBorder.none,
        hintText: hintText,
        hintStyle: context.textTheme.labelLarge?.copyWith(
          color: context.tokens.contentTertiaryColor,
        ),
        filled: true,
        fillColor: fillColor ?? context.tokens.surfaceSecondaryColor,
        contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        prefixIcon: Padding(
          padding: const EdgeInsetsDirectional.only(start: 16, end: 8),
          child: SvgPicture.asset(
            'assets/icons/search.svg',
            color: context.tokens.contentTertiaryColor,
          ),
        ),
        prefixIconConstraints: BoxConstraints(maxHeight: 20.h, minWidth: 20.w),
      ),
    );
  }
}
