import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:yap/theme/theme_extensions.dart';

class EditScreenTextField extends StatefulWidget {
  final String? initialValue;
  final String fieldName;
  final Function(String fieldName, String change) onChange;
  final Function(
    String fieldName,
  ) onTap;

  EditScreenTextField(
      {this.initialValue,
      required this.fieldName,
      required this.onChange,
      required this.onTap});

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
    _suffixText = (30 - _controller.text.length).toString();
    _controller.addListener(_updateSuffixText);
  }

  void _updateSuffixText() {
    setState(() {
      _suffixText = (30 - _controller.text.length).toString();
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
      decoration: InputDecoration(
        filled: true,
        fillColor: const Color(0xFFF7F7F7),
        hintText: widget.fieldName,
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
      style: context.textTheme.labelMedium
          ?.copyWith(color: context.tokens.contentPrimaryColor),
      maxLength: 30,
      buildCounter: (context,
              {required currentLength, required isFocused, maxLength}) =>
          null,
    );
  }
}
