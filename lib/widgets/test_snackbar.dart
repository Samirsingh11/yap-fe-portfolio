import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:yap/utils/globals.dart';

enum SnackBarType { success, error, gift, info }

const kDefaultSnackBarPopAnimation = Duration(milliseconds: 300);
const kDefaultSnackBarShowAnimation = Duration(milliseconds: 1500);

void showSuccessSnackBar(
  BuildContext context,
  String text, {
  Duration popDuration = kDefaultSnackBarPopAnimation,
  Duration showDuration = kDefaultSnackBarShowAnimation,
  DismissDirection dismissDirection = DismissDirection.down,
  bool showCloseIcon = true,
}) {
  showSnackBar(
    Globals.getContext() ?? context,
    text,
    popDuration: popDuration,
    showDuration: showDuration,
    snackBarType: SnackBarType.success,
    dismissDirection: dismissDirection,
    showCloseIcon: showCloseIcon,
  );
}

void showErrorSnackBar(
  BuildContext context,
  String text, {
  Duration popDuration = kDefaultSnackBarPopAnimation,
  Duration showDuration = kDefaultSnackBarShowAnimation,
  DismissDirection dismissDirection = DismissDirection.down,
  bool showCloseIcon = true,
}) {
  showSnackBar(
    Globals.getContext() ?? context,
    text,
    popDuration: popDuration,
    showDuration: showDuration,
    snackBarType: SnackBarType.error,
    dismissDirection: dismissDirection,
    showCloseIcon: showCloseIcon,
  );
}

void showSnackBar(
  BuildContext context,
  String text, {
  required SnackBarType snackBarType,
  Duration popDuration = kDefaultSnackBarPopAnimation,
  Duration showDuration = kDefaultSnackBarShowAnimation,
  DismissDirection dismissDirection = DismissDirection.down,
  bool showCloseIcon = true,
}) {
  if (text.isEmpty) return;

  final overlay = Overlay.of(Globals.getContext() ?? context);
  final overlayEntry = OverlayEntry(
    builder: (context) => AnimatedSnackBar(
      text: text,
      snackBarType: snackBarType,
      popDuration: popDuration,
      showDuration: showDuration,
      dismissDirection: dismissDirection,
      showCloseIcon: showCloseIcon,
    ),
  );

  overlay.insert(overlayEntry);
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
      curve: Curves.easeOut,
    ));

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
        backgroundColor = Color(0xffB32306);
        break;
      case SnackBarType.info:
        textColor = const Color(0xff171717);
        backgroundColor = Color(0xffDDDDDD);
        break;
      case SnackBarType.gift:
        textColor = const Color(0xffFFFFFF);
        gradientColors = [Color(0xff427DFF), Color(0xff2F1EF3)];
        break;
    }

    return Align(
      alignment: Alignment(0, 0.92),
      child: Dismissible(
        direction: dismissDirection,
        key: UniqueKey(),
        onDismissed: (_) => onDismiss(),
        child: Material(
          color: Colors.transparent,
          child: Container(
            width: 320.w,
            height: 44.h,
            padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 16.w),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8.r),
              color: backgroundColor ?? null,
              gradient: backgroundColor == null
                  ? LinearGradient(
                      colors: gradientColors!,
                      begin: Alignment(0, -1),
                      end: Alignment(0, 1))
                  : null,
            ),
            child: Center(
                child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Expanded(
                  child: Text(
                    text,
                    maxLines: 1,
                    overflow: TextOverflow.visible,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: textColor,
                        ),
                  ),
                ),
                if (showCloseIcon)
                  Container(
                    width: 15.5.w,
                    height: 44.h,
                    // color: Colors.red,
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
