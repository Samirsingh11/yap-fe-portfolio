import 'dart:io' show Platform;
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:yap/utils/constants.dart';

class CustomTextFormatter {
  const CustomTextFormatter(
      {required this.regex,
      this.textStyle,
      this.recognizer,
      this.shouldOverride = true,
      this.replacements,
      this.replacementIds});

  final RegExp regex;
  final TextStyle? textStyle;
  final GestureRecognizer Function(int)? recognizer;
  final bool shouldOverride;
  final List<String>? replacements;
  final List<int>? replacementIds;
}

class EmojiTextFormatter extends CustomTextFormatter {
  EmojiTextFormatter({
    TextStyle? style,
  }) : super(
          regex: Constants.emojiRegex,
          textStyle: Platform.isIOS
              ? style?.copyWith(
                  fontSize: (style.fontSize)! * 1.50,
                  height: 1,
                  letterSpacing: 2,
                )
              : style,
        );
}

class CustomTextWidget extends Text {
  CustomTextWidget({
    super.key,
    required String text,
    required List<CustomTextFormatter> formatters,
    TextStyle? style,
    StrutStyle? strutStyle,
    TextAlign? textAlign,
    TextDirection? textDirection,
    Locale? locale,
    bool? softWrap,
    TextOverflow? overflow,
    double? textScaleFactor,
    int? maxLines,
    String? semanticsLabel,
    TextWidthBasis? textWidthBasis,
    ui.TextHeightBehavior? textHeightBehavior,
    Color? selectionColor,
  }) : super.rich(
          _parse(text, formatters, style),
          style: style,
          strutStyle: strutStyle,
          textAlign: textAlign,
          textDirection: textDirection,
          locale: locale,
          softWrap: softWrap,
          overflow: overflow,
          textScaler: textScaleFactor == null
              ? null
              : TextScaler.linear(textScaleFactor),
          maxLines: maxLines,
          semanticsLabel: semanticsLabel,
          textWidthBasis: textWidthBasis,
          textHeightBehavior: textHeightBehavior,
          selectionColor: selectionColor,
        );

  static TextSpan _parse(
    String text,
    List<CustomTextFormatter> formatters,
    TextStyle? style,
  ) {
    TextSpan textSpan = TextSpan(children: [TextSpan(text: text)]);

    for (final formatter in formatters) {
      List<InlineSpan> spans = [];
      int match = 0;

      textSpan.visitChildren(
        (span) {
          span.toPlainText().splitMapJoin(
            formatter.regex,
            onMatch: (m) {
              String? text = m.group(0);

              if (formatter.replacements != null) {
                int index = int.parse(m.group(1)!);
                text = formatter.replacements?[index];
              }

              spans.add(
                TextSpan(
                  text: text,
                  style: formatter.shouldOverride
                      ? formatter.textStyle
                      : (span.style ?? const TextStyle())
                          .merge(formatter.textStyle),
                  recognizer:
                      formatter.recognizer?.call(int.parse(m.group(1)!)),
                ),
              );
              match++;
              return m.group(0)!;
            },
            onNonMatch: (s) {
              spans.add(
                span is TextSpan
                    ? span.copyWith(text: s)
                    : TextSpan(text: s, style: span.style),
              );
              return s;
            },
          );
          return true;
        },
      );

      textSpan = TextSpan(children: spans);
    }

    return textSpan;
  }
}

extension CustomTextSpanCopyWith on TextSpan {
  TextSpan copyWith({
    String? text,
    TextStyle? style,
    List<InlineSpan>? children,
    GestureRecognizer? recognizer,
    MouseCursor? mouseCursor,
    PointerEnterEventListener? onEnter,
    PointerExitEventListener? onExit,
    String? semanticsLabel,
    ui.Locale? locale,
    bool? spellOut,
  }) {
    return TextSpan(
      text: text ?? this.text,
      style: style ?? this.style,
      children: children ?? this.children,
      recognizer: recognizer ?? this.recognizer,
      mouseCursor: mouseCursor ?? this.mouseCursor,
      onEnter: onEnter ?? this.onEnter,
      onExit: onExit ?? this.onExit,
      semanticsLabel: semanticsLabel ?? this.semanticsLabel,
      locale: locale ?? this.locale,
      spellOut: spellOut ?? this.spellOut,
    );
  }
}

class CustomTextSpan extends TextSpan {
  CustomTextSpan({
    required RegExp regex,
    String? text,
    super.style,
    TextStyle? matchedStyle,
    List<TextSpan>? children,
    GestureRecognizer? recognizer,
  }) : super(
          children: _parse(
            regex,
            text,
            style,
            matchedStyle,
            children,
            recognizer,
          ),
        );

  static List<TextSpan> _parse(
    RegExp regex,
    String? text,
    TextStyle? style,
    TextStyle? matchedStyle,
    List<TextSpan>? children,
    GestureRecognizer? recognizer,
  ) {
    if (text == null) return [];

    final emojiStyle = Platform.isIOS ? matchedStyle : style;

    final spans = <TextSpan>[];

    _check(
      text,
      regex,
      onMatch: (m) {
        spans.add(
          TextSpan(text: m, style: emojiStyle, recognizer: recognizer),
        );
      },
      onNonMatch: (n) {
        spans.add(TextSpan(text: n));
      },
    );

    if (children == null) return spans;

    for (final span in children) {
      _check(
        span.toPlainText(),
        regex,
        onMatch: (m) {
          spans.add(
            TextSpan(text: m, style: emojiStyle, recognizer: recognizer),
          );
        },
        onNonMatch: (n) {
          spans.add(TextSpan(text: n));
        },
      );

      span.visitChildren(
        (span) {
          _check(
            span.toPlainText(),
            regex,
            onMatch: (m) {
              spans.add(
                TextSpan(text: m, style: emojiStyle, recognizer: recognizer),
              );
            },
            onNonMatch: (n) {
              spans.add(TextSpan(text: n));
            },
          );
          return true;
        },
      );
    }

    return spans;
  }

  static void _check(
    String text,
    RegExp regex, {
    void Function(String? m)? onMatch,
    void Function(String? n)? onNonMatch,
  }) {
    text.splitMapJoin(
      regex,
      onMatch: (m) {
        onMatch?.call(m.group(0));
        return '';
      },
      onNonMatch: (s) {
        onNonMatch?.call(s);
        return '';
      },
    );
  }
}

/// A "polyfix" [TextSpan] that properly renders Emojis at the correct size
/// and vertical-alignment for the given [style].
///
/// See https://github.com/flutter/flutter/issues/28894
class EmojiTextSpan extends CustomTextSpan {
  EmojiTextSpan({
    required TextSpan span,
    super.style,
    super.recognizer,
  }) : super(
          regex: Constants.emojiRegex,
          matchedStyle: style?.copyWith(
            fontSize: (style.fontSize)! * 1.50,
            height: 1,
            letterSpacing: 2,
          ),
          children: [span],
        );
}

class LinkTextSpan extends CustomTextSpan {
  LinkTextSpan({
    required TextSpan span,
    super.style,
    super.matchedStyle,
    super.recognizer,
  }) : super(
          regex: Constants.linkRegex,
          children: [span],
        );
}
