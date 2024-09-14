import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:yap/theme/theme_extensions.dart';

class EditScreenTextField extends StatefulWidget {
  final String? initialValue;
  final String fieldName;
  final String? hintTexts;
  final int limit;
  final FocusNode? focusNode;
  final Function(String fieldName, String change) onChange;
  final Function(
    String fieldName,
  ) onTap;

  EditScreenTextField(
      {this.initialValue,
      required this.fieldName,
      required this.onChange,
      this.focusNode,
      this.hintTexts,
      int? limit,
      required this.onTap})
      : limit = limit ?? 30;

  @override
  _EditScreenTextFieldState createState() => _EditScreenTextFieldState();
}

class _EditScreenTextFieldState extends State<EditScreenTextField> {
  late TextEditingController _controller;
  String _suffixText = '0';

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialValue ?? '');
    _suffixText = (widget.limit - _controller.text.length).toString();
    _controller.addListener(_updateSuffixText);
  }

  void _updateSuffixText() {
    setState(() {
      _suffixText = (widget.limit - _controller.text.length).toString();
    });
  }

  @override
  void dispose() {
    _controller.removeListener(_updateSuffixText);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      onTap: () {
        widget.onTap(widget.fieldName);
      },
      controller: _controller,
      onChanged: (change) {
        widget.onChange(widget.fieldName, change);
      },
      focusNode: widget.focusNode,
      decoration: InputDecoration(
        filled: true,
        fillColor: const Color(0xFFF7F7F7),
        hintText: widget.hintTexts ?? widget.fieldName,
        hintStyle: context.textTheme.labelMedium
            ?.copyWith(color: context.tokens.contentTertiaryColor),
        suffixText: _suffixText,
        suffixStyle: context.textTheme.labelSmall
            ?.copyWith(color: context.tokens.contentTertiaryColor),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.0),
          borderSide: BorderSide.none,
        ),
        contentPadding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
      ),
      textCapitalization: TextCapitalization.words,
      style: context.textTheme.labelMedium
          ?.copyWith(color: context.tokens.contentPrimaryColor),
      maxLength: widget.limit,
      buildCounter: (context,
              {required currentLength, required isFocused, maxLength}) =>
          null,
    );
  }
}
