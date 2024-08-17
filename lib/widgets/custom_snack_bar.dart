import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:yap/utils/globals.dart';

enum SnackBarType { success, error, gift, info }

const kDefaultSnackBarPopAnimationMilis = 500;
const kDefaultSnackBarShowAnimationMilis = 3500;
const kDefaultSnackBarPopAnimation =
    Duration(milliseconds: kDefaultSnackBarPopAnimationMilis);
const kDefaultSnackBarShowAnimation =
    Duration(milliseconds: kDefaultSnackBarShowAnimationMilis);

void showSuccessSnackBar(
  String text, {
  int? popDuration = kDefaultSnackBarPopAnimationMilis,
  int? showDuration = kDefaultSnackBarShowAnimationMilis,
  DismissDirection dismissDirection = DismissDirection.down,
  bool showCloseIcon = true,
}) {
  showSnackBar(
    text,
    popDuration: popDuration,
    showDuration: showDuration,
    snackBarType: SnackBarType.success,
    dismissDirection: dismissDirection,
    showCloseIcon: showCloseIcon,
  );
}

void showErrorSnackBar(
  String text, {
  int? popDuration = kDefaultSnackBarPopAnimationMilis,
  int? showDuration = kDefaultSnackBarShowAnimationMilis,
  DismissDirection dismissDirection = DismissDirection.down,
  bool showCloseIcon = true,
}) {
  showSnackBar(
    text,
    popDuration: popDuration,
    showDuration: showDuration,
    snackBarType: SnackBarType.error,
    dismissDirection: dismissDirection,
    showCloseIcon: showCloseIcon,
  );
}

void showSnackBar(
  String text, {
  required SnackBarType snackBarType,
  int? popDuration = kDefaultSnackBarPopAnimationMilis,
  int? showDuration = kDefaultSnackBarShowAnimationMilis,
  DismissDirection dismissDirection = DismissDirection.down,
  bool showCloseIcon = true,
}) {
  final overlay = Globals.navigatorKey.currentState?.overlay;

  final overlayEntry = OverlayEntry(
    builder: (context) => AnimatedSnackBar(
      text: text,
      snackBarType: snackBarType,
      popDuration: Duration(milliseconds: popDuration!),
      showDuration: Duration(milliseconds: showDuration!),
      dismissDirection: dismissDirection,
      showCloseIcon: showCloseIcon,
    ),
  );

  overlay?.insert(overlayEntry);
}

class AnimatedSnackBar extends StatefulWidget {
  final String text;
  final SnackBarType snackBarType;
  final Duration popDuration;
  final Duration showDuration;
  final bool showCloseIcon;
  final DismissDirection dismissDirection;

  const AnimatedSnackBar({
    Key? key,
    required this.text,
    required this.snackBarType,
    required this.showDuration,
    required this.popDuration,
    required this.showCloseIcon,
    required this.dismissDirection,
  }) : super(key: key);

  @override
  _AnimatedSnackBarState createState() => _AnimatedSnackBarState();
}

class _AnimatedSnackBarState extends State<AnimatedSnackBar>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _offsetAnimation;
  bool _isDisposed = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: widget.popDuration,
      vsync: this,
    );

    _offsetAnimation = Tween<Offset>(
      begin: const Offset(0, 1),
      end: Offset.zero,
    ).animate(CurvedAnimation(
        parent: _controller,
        curve: Curves.easeIn,
        reverseCurve: Curves.easeIn));

    _controller.forward();

    final floatDuration = widget.popDuration > widget.showDuration
        ? widget.popDuration
        : widget.showDuration;

    Future.delayed(floatDuration, () {
      if (!_isDisposed) {
        _controller.reverse();
      }
    });
  }

  @override
  void dispose() {
    _isDisposed = true;
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SlideTransition(
      position: _offsetAnimation,
      child: CustomSnackBar(
        text: widget.text,
        snackBarType: widget.snackBarType,
        showCloseIcon: widget.showCloseIcon,
        dismissDirection: widget.dismissDirection,
        onDismiss: () {
          if (!_isDisposed) {
            _controller.reverse().then((_) {
              if (!_isDisposed && mounted) {
                // Navigator.of(context).pop();
              }
            });
          }
        },
      ),
    );
  }
}

class CustomSnackBar extends StatelessWidget {
  final String text;
  final SnackBarType snackBarType;
  final bool showCloseIcon;
  final DismissDirection dismissDirection;
  final VoidCallback onDismiss;

  const CustomSnackBar({
    Key? key,
    required this.text,
    required this.snackBarType,
    required this.showCloseIcon,
    required this.dismissDirection,
    required this.onDismiss,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    Color textColor;
    Color? backgroundColor;
    List<Color>? gradientColors;

    switch (snackBarType) {
      case SnackBarType.success:
        textColor = const Color(0xffFFFFFF);
        backgroundColor = const Color(0xff07794C);
        break;
      case SnackBarType.error:
        textColor = const Color(0xffFFFFFF);
        backgroundColor = const Color(0xffB32306);
        break;
      case SnackBarType.info:
        textColor = const Color(0xff171717);
        backgroundColor = const Color(0xffDDDDDD);
        break;
      case SnackBarType.gift:
        textColor = const Color(0xffFFFFFF);
        gradientColors = [const Color(0xff427DFF), const Color(0xff2F1EF3)];
        break;
    }

    final textStyle = Theme.of(context).textTheme.labelSmall?.copyWith(
          color: textColor,
        );

    final textSpan = TextSpan(text: text, style: textStyle);
    final textPainter = TextPainter(
      text: textSpan,
      maxLines: 2,
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: 288.w);

    final textHeight = textPainter.size.height;

    return Align(
      alignment: const Alignment(0, 0.92),
      child: Dismissible(
        direction: dismissDirection,
        key: UniqueKey(),
        onDismissed: (_) => onDismiss(),
        child: Material(
          color: Colors.transparent,
          child: Container(
            width: 320.w,
            height: textHeight + 24.h,
            padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 16.w),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8.r),
              color: backgroundColor,
              gradient: backgroundColor == null
                  ? LinearGradient(
                      colors: gradientColors!,
                      begin: const Alignment(0, -1),
                      end: const Alignment(0, 1))
                  : null,
            ),
            child: Center(
                child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Expanded(
                  child: Text(
                    text,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: textStyle,
                  ),
                ),
                if (showCloseIcon)
                  Container(
                    width: 15.5.w,
                    height: textHeight + 24.h,
                    child: IconButton(
                      icon: Icon(Icons.close, color: textColor),
                      onPressed: onDismiss,
                      padding: EdgeInsets.zero,
                    ),
                  ),
              ],
            )),
          ),
        ),
      ),
    );
  }
}
